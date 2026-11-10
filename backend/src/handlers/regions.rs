use axum::{extract::State, http::StatusCode, response::Json};
use sqlx::PgPool;

use crate::models::{category::WasteCategory, region::Region};

#[utoipa::path(
    get,
    path = "/api/regions",
    responses(
        (status = 200, description = "Daftar Wilayah Kecamatan Kota Bandar Lampung", body = Vec<Region>)
    ),
    tag = "Master Data"
)]
pub async fn list_regions(
    State(pool): State<PgPool>,
) -> Result<Json<Vec<Region>>, (StatusCode, String)> {
    let rows = sqlx::query_as!(
        Region,
        "SELECT id, name, description, created_at FROM regions ORDER BY name ASC"
    )
    .fetch_all(&pool)
    .await
    .map_err(|e| (StatusCode::INTERNAL_SERVER_ERROR, e.to_string()))?;

    Ok(Json(rows))
}

#[utoipa::path(
    get,
    path = "/api/categories",
    responses(
        (status = 200, description = "Daftar Kategori Sampah", body = Vec<WasteCategory>)
    ),
    tag = "Master Data"
)]
pub async fn list_categories(
    State(pool): State<PgPool>,
) -> Result<Json<Vec<WasteCategory>>, (StatusCode, String)> {
    let rows = sqlx::query_as!(
        WasteCategory,
        "SELECT id, name, code, description, is_recyclable FROM waste_categories ORDER BY id ASC"
    )
    .fetch_all(&pool)
    .await
    .map_err(|e| (StatusCode::INTERNAL_SERVER_ERROR, e.to_string()))?;

    Ok(Json(rows))
}

#[derive(serde::Serialize, utoipa::ToSchema)]
pub struct OfficerInfo {
    pub id: i32,
    pub name: String,
    pub email: String,
    pub phone: Option<String>,
    pub region_name: Option<String>,
}

#[utoipa::path(
    get,
    path = "/api/officers",
    responses(
        (status = 200, description = "Daftar Petugas Kebersihan Aktif", body = Vec<OfficerInfo>)
    ),
    tag = "Master Data"
)]
pub async fn list_officers(
    State(pool): State<PgPool>,
) -> Result<Json<Vec<OfficerInfo>>, (StatusCode, String)> {
    let rows = sqlx::query!(
        r#"
        SELECT u.id, u.name, u.email, u.phone, rg.name as region_name
        FROM users u
        LEFT JOIN regions rg ON u.region_id = rg.id
        WHERE u.role_id = 2 AND u.is_active = TRUE
        ORDER BY u.name ASC
        "#
    )
    .fetch_all(&pool)
    .await
    .map_err(|e| (StatusCode::INTERNAL_SERVER_ERROR, e.to_string()))?;

    let officers = rows
        .into_iter()
        .map(|r| OfficerInfo {
            id: r.id,
            name: r.name,
            email: r.email,
            phone: r.phone,
            region_name: r.region_name,
        })
        .collect();

    Ok(Json(officers))
}

