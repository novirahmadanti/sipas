use axum::{
    extract::State,
    http::StatusCode,
    response::Json,
    Extension,
};
use sqlx::PgPool;
use tracing::{error, info};

use crate::{
    config::AppConfig,
    models::user::{AuthResponse, LoginRequest, RegisterRequest, UserProfileResponse},
    utils::{
        hash::{hash_password, verify_password},
        jwt::{create_jwt, Claims},
    },
};

#[utoipa::path(
    post,
    path = "/api/auth/register",
    request_body = RegisterRequest,
    responses(
        (status = 201, description = "Registrasi Berhasil", body = AuthResponse),
        (status = 400, description = "Email sudah terdaftar atau input tidak valid")
    ),
    tag = "Authentication"
)]
pub async fn register(
    State(pool): State<PgPool>,
    State(config): State<AppConfig>,
    Json(payload): Json<RegisterRequest>,
) -> Result<(StatusCode, Json<AuthResponse>), (StatusCode, String)> {
    if payload.email.trim().is_empty() || payload.password.trim().is_empty() {
        return Err((StatusCode::BAD_REQUEST, "Email dan password wajib diisi".to_string()));
    }

    let hashed_pw = hash_password(&payload.password)
        .map_err(|e| (StatusCode::INTERNAL_SERVER_ERROR, e))?;

    // SEC-01 FIX: Registrasi publik mutlak hanya untuk role Masyarakat (ID: 1).
    // Akun Petugas/Admin hanya dapat dibuat melalui proses verifikasi internal DLH.
    let role_id: i32 = 1;

    let record = sqlx::query!(
        r#"
        INSERT INTO users (role_id, region_id, name, email, password_hash, phone, is_active)
        VALUES ($1, $2, $3, $4, $5, $6, TRUE)
        RETURNING id, name, email, phone, role_id, region_id, created_at
        "#,
        role_id,
        payload.region_id,
        payload.name,
        payload.email.to_lowercase(),
        hashed_pw,
        payload.phone
    )
    .fetch_one(&pool)
    .await
    .map_err(|e| {
        error!("Error registering user: {:?}", e);
        (StatusCode::BAD_REQUEST, "Gagal registrasi: Email mungkin sudah terdaftar".to_string())
    })?;

    let role_name = match record.role_id {
        1 => "Masyarakat",
        2 => "Petugas",
        3 => "Admin",
        4 => "Pimpinan",
        _ => "Masyarakat",
    }.to_string();

    let region_name = if let Some(rid) = record.region_id {
        sqlx::query_scalar!("SELECT name FROM regions WHERE id = $1", rid)
            .fetch_optional(&pool)
            .await
            .ok()
            .flatten()
    } else {
        None
    };

    let token = create_jwt(
        record.id,
        &record.email,
        &record.name,
        record.role_id,
        &role_name,
        record.region_id,
        &config.jwt_secret,
        config.jwt_expiration_hours,
    )
    .map_err(|e| (StatusCode::INTERNAL_SERVER_ERROR, format!("JWT error: {}", e)))?;

    info!("User registered successfully: {} ({})", record.name, record.email);

    Ok((
        StatusCode::CREATED,
        Json(AuthResponse {
            token,
            token_type: "Bearer".to_string(),
            expires_in_hours: config.jwt_expiration_hours,
            user: UserProfileResponse {
                id: record.id,
                name: record.name,
                email: record.email,
                phone: record.phone,
                role_id: record.role_id,
                role_name,
                region_id: record.region_id,
                region_name,
                created_at: record.created_at,
            },
        }),
    ))
}

#[utoipa::path(
    post,
    path = "/api/auth/login",
    request_body = LoginRequest,
    responses(
        (status = 200, description = "Login Berhasil", body = AuthResponse),
        (status = 401, description = "Kredensial tidak valid")
    ),
    tag = "Authentication"
)]
pub async fn login(
    State(pool): State<PgPool>,
    State(config): State<AppConfig>,
    Json(payload): Json<LoginRequest>,
) -> Result<Json<AuthResponse>, (StatusCode, String)> {
    let email_clean = payload.email.trim().to_lowercase();

    let user_row = sqlx::query!(
        r#"
        SELECT u.id, u.name, u.email, u.password_hash, u.phone, u.role_id, u.region_id, u.is_active, u.created_at,
               r.name as role_name, rg.name as region_name
        FROM users u
        JOIN roles r ON u.role_id = r.id
        LEFT JOIN regions rg ON u.region_id = rg.id
        WHERE LOWER(u.email) = $1
        "#,
        email_clean
    )
    .fetch_optional(&pool)
    .await
    .map_err(|e| {
        error!("DB error during login: {:?}", e);
        (StatusCode::INTERNAL_SERVER_ERROR, "Database error".to_string())
    })?
    .ok_or((StatusCode::UNAUTHORIZED, "Email atau password salah".to_string()))?;

    if !user_row.is_active.unwrap_or(true) {
        return Err((StatusCode::FORBIDDEN, "Akun Anda telah dinonaktifkan oleh Administrator".to_string()));
    }

    if !verify_password(&payload.password, &user_row.password_hash) {
        return Err((StatusCode::UNAUTHORIZED, "Email atau password salah".to_string()));
    }

    let token = create_jwt(
        user_row.id,
        &user_row.email,
        &user_row.name,
        user_row.role_id,
        &user_row.role_name,
        user_row.region_id,
        &config.jwt_secret,
        config.jwt_expiration_hours,
    )
    .map_err(|e| (StatusCode::INTERNAL_SERVER_ERROR, format!("JWT error: {}", e)))?;

    info!("User login successful: {} [{}]", user_row.name, user_row.role_name);

    Ok(Json(AuthResponse {
        token,
        token_type: "Bearer".to_string(),
        expires_in_hours: config.jwt_expiration_hours,
        user: UserProfileResponse {
            id: user_row.id,
            name: user_row.name,
            email: user_row.email,
            phone: user_row.phone,
            role_id: user_row.role_id,
            role_name: user_row.role_name,
            region_id: user_row.region_id,
            region_name: user_row.region_name,
            created_at: user_row.created_at,
        },
    }))
}

#[utoipa::path(
    get,
    path = "/api/auth/me",
    responses(
        (status = 200, description = "Profil Pengguna", body = UserProfileResponse),
        (status = 401, description = "Unauthorized")
    ),
    security(("BearerAuth" = [])),
    tag = "Authentication"
)]
pub async fn get_me(
    State(pool): State<PgPool>,
    Extension(claims): Extension<Claims>,
) -> Result<Json<UserProfileResponse>, (StatusCode, String)> {
    let user_row = sqlx::query!(
        r#"
        SELECT u.id, u.name, u.email, u.phone, u.role_id, u.region_id, u.created_at,
               r.name as role_name, rg.name as region_name
        FROM users u
        JOIN roles r ON u.role_id = r.id
        LEFT JOIN regions rg ON u.region_id = rg.id
        WHERE u.id = $1
        "#,
        claims.sub
    )
    .fetch_optional(&pool)
    .await
    .map_err(|e| (StatusCode::INTERNAL_SERVER_ERROR, e.to_string()))?
    .ok_or((StatusCode::NOT_FOUND, "User tidak ditemukan".to_string()))?;

    Ok(Json(UserProfileResponse {
        id: user_row.id,
        name: user_row.name,
        email: user_row.email,
        phone: user_row.phone,
        role_id: user_row.role_id,
        role_name: user_row.role_name,
        region_id: user_row.region_id,
        region_name: user_row.region_name,
        created_at: user_row.created_at,
    }))
}

