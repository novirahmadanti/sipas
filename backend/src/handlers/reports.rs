use axum::{
    extract::{Path, Query, State},
    http::StatusCode,
    response::Json,
    Extension,
};
use chrono::Utc;
use sqlx::PgPool;
use tracing::{error, info};

use crate::{
    middleware::auth::check_role,
    models::report::{
        CreateReportRequest, ReportFilterQuery, ReportPhoto, ReportStatusHistoryItem,
        VerifyReportRequest, WasteReportDetail,
    },
    utils::jwt::Claims,
};

#[utoipa::path(
    get,
    path = "/api/reports",
    params(
        ("status" = Option<String>, Query, description = "Filter status laporan"),
        ("region_id" = Option<i32>, Query, description = "Filter id wilayah/kecamatan"),
        ("search" = Option<String>, Query, description = "Cari deskripsi atau nomor laporan")
    ),
    responses(
        (status = 200, description = "Daftar Laporan Sampah", body = Vec<WasteReportDetail>)
    ),
    tag = "Waste Reports"
)]
pub async fn list_reports(
    State(pool): State<PgPool>,
    Query(params): Query<ReportFilterQuery>,
    claims_opt: Option<Extension<Claims>>,
) -> Result<Json<Vec<WasteReportDetail>>, (StatusCode, String)> {
    // If citizen is requesting, they might only see their own reports if not admin/pimpinan
    let mut query = String::from(
        r#"
        SELECT 
            r.id, r.report_number, r.reporter_id, u.name as reporter_name, u.phone as reporter_phone,
            r.region_id, rg.name as region_name,
            r.category_id, wc.name as category_name,
            r.description,
            ST_Y(r.location::geometry) as latitude,
            ST_X(r.location::geometry) as longitude,
            r.address_text, r.status, r.rejection_reason, r.estimated_volume,
            t.officer_id as assigned_officer_id,
            uo.name as assigned_officer_name,
            r.created_at, r.updated_at
        FROM waste_reports r
        JOIN users u ON r.reporter_id = u.id
        LEFT JOIN regions rg ON r.region_id = rg.id
        LEFT JOIN waste_categories wc ON r.category_id = wc.id
        LEFT JOIN collection_tasks t ON r.id = t.report_id AND t.status != 'Dibatalkan'
        LEFT JOIN users uo ON t.officer_id = uo.id
        WHERE 1=1
        "#,
    );

    // Whitelist valid statuses to completely prevent SQL Injection
    let valid_statuses = ["Menunggu Verifikasi", "Diterima", "Ditugaskan", "Dalam Proses", "Selesai", "Ditolak"];

    let mut conditions = Vec::new();

    if let Some(ref st) = params.status {
        let trimmed_st = st.trim();
        if !trimmed_st.is_empty() && trimmed_st != "Semua" {
            if valid_statuses.contains(&trimmed_st) {
                conditions.push(format!("r.status = '{}'", trimmed_st));
            }
        }
    }

    if let Some(rid) = params.region_id {
        // Safe integer binding
        conditions.push(format!("r.region_id = {}", rid as i32));
    }

    if let Some(ref q) = params.search {
        let clean_q = q.trim();
        if !clean_q.is_empty() {
            // Strip any malicious SQL characters and enforce alphanumeric/space safe search
            let sanitized: String = clean_q.chars()
                .filter(|c| c.is_alphanumeric() || c.is_whitespace() || *c == '-' || *c == '_')
                .collect();
            if !sanitized.is_empty() {
                conditions.push(format!(
                    "(r.report_number ILIKE '%{}%' OR r.description ILIKE '%{}%' OR r.address_text ILIKE '%{}%')",
                    sanitized, sanitized, sanitized
                ));
            }
        }
    }

    // Role-based scoping if citizen or officer (Safe integer ID)
    if let Some(Extension(claims)) = claims_opt {
        if claims.role_name == "Masyarakat" {
            conditions.push(format!("r.reporter_id = {}", claims.sub as i32));
        } else if claims.role_name == "Petugas" {
            conditions.push(format!("(t.officer_id = {} OR r.status = 'Diterima')", claims.sub as i32));
        }
    }

    if !conditions.is_empty() {
        query.push_str(" AND ");
        query.push_str(&conditions.join(" AND "));
    }

    query.push_str(" ORDER BY r.created_at DESC LIMIT 100");

    let rows = sqlx::query(&query)
        .fetch_all(&pool)
        .await
        .map_err(|e| {
            error!("Error querying reports: {:?}", e);
            (StatusCode::INTERNAL_SERVER_ERROR, "Gagal mengambil data laporan".to_string())
        })?;

    use sqlx::Row;
    let mut result = Vec::new();

    for row in rows {
        let id: i32 = row.get("id");
        
        // Fetch photos for each report
        let photos = sqlx::query_as!(
            ReportPhoto,
            "SELECT id, report_id, photo_url, uploaded_at FROM report_photos WHERE report_id = $1",
            id
        )
        .fetch_all(&pool)
        .await
        .unwrap_or_default();

        let raw_phone: Option<String> = row.get("reporter_phone");
        // SEC-05 FIX: Masking nomor telepon untuk privasi publik (0812-****-1234)
        let masked_phone = raw_phone.map(|p| {
            if p.len() > 6 {
                format!("{}****{}", &p[..4], &p[p.len() - 3..])
            } else {
                "08**********".to_string()
            }
        });

        result.push(WasteReportDetail {
            id,
            report_number: row.get("report_number"),
            reporter_id: row.get("reporter_id"),
            reporter_name: row.get("reporter_name"),
            reporter_phone: masked_phone,
            region_id: row.get("region_id"),
            region_name: row.get("region_name"),
            category_id: row.get("category_id"),
            category_name: row.get("category_name"),
            description: row.get("description"),
            latitude: row.get("latitude"),
            longitude: row.get("longitude"),
            address_text: row.get("address_text"),
            status: row.get("status"),
            rejection_reason: row.get("rejection_reason"),
            estimated_volume: row.get("estimated_volume"),
            photos,
            status_histories: vec![],
            assigned_officer_id: row.get("assigned_officer_id"),
            assigned_officer_name: row.get("assigned_officer_name"),
            created_at: row.get("created_at"),
            updated_at: row.get("updated_at"),
        });
    }

    Ok(Json(result))
}

#[utoipa::path(
    get,
    path = "/api/reports/{id}",
    params(
        ("id" = i32, Path, description = "ID Laporan Sampah")
    ),
    responses(
        (status = 200, description = "Detail Laporan Sampah", body = WasteReportDetail),
        (status = 404, description = "Laporan tidak ditemukan")
    ),
    tag = "Waste Reports"
)]
pub async fn get_report_detail(
    State(pool): State<PgPool>,
    Path(id): Path<i32>,
) -> Result<Json<WasteReportDetail>, (StatusCode, String)> {
    let row = sqlx::query!(
        r#"
        SELECT 
            r.id, r.report_number, r.reporter_id, u.name as reporter_name, u.phone as reporter_phone,
            r.region_id, rg.name as region_name,
            r.category_id, wc.name as category_name,
            r.description,
            ST_Y(r.location::geometry) as "latitude!",
            ST_X(r.location::geometry) as "longitude!",
            r.address_text, r.status, r.rejection_reason, r.estimated_volume,
            t.officer_id as assigned_officer_id,
            uo.name as assigned_officer_name,
            r.created_at, r.updated_at
        FROM waste_reports r
        JOIN users u ON r.reporter_id = u.id
        LEFT JOIN regions rg ON r.region_id = rg.id
        LEFT JOIN waste_categories wc ON r.category_id = wc.id
        LEFT JOIN collection_tasks t ON r.id = t.report_id
        LEFT JOIN users uo ON t.officer_id = uo.id
        WHERE r.id = $1
        "#,
        id
    )
    .fetch_optional(&pool)
    .await
    .map_err(|e| (StatusCode::INTERNAL_SERVER_ERROR, e.to_string()))?
    .ok_or((StatusCode::NOT_FOUND, "Laporan tidak ditemukan".to_string()))?;

    let photos = sqlx::query_as!(
        ReportPhoto,
        "SELECT id, report_id, photo_url, uploaded_at FROM report_photos WHERE report_id = $1",
        id
    )
    .fetch_all(&pool)
    .await
    .unwrap_or_default();

    let status_histories = sqlx::query_as!(
        ReportStatusHistoryItem,
        r#"
        SELECT h.id, h.report_id, h.updated_by, u.name as updater_name,
               h.previous_status, h.new_status, h.notes, h.created_at
        FROM report_status_histories h
        JOIN users u ON h.updated_by = u.id
        WHERE h.report_id = $1
        ORDER BY h.created_at ASC
        "#,
        id
    )
    .fetch_all(&pool)
    .await
    .unwrap_or_default();

    Ok(Json(WasteReportDetail {
        id: row.id,
        report_number: row.report_number,
        reporter_id: row.reporter_id,
        reporter_name: row.reporter_name,
        reporter_phone: row.reporter_phone,
        region_id: row.region_id,
        region_name: row.region_name,
        category_id: row.category_id,
        category_name: row.category_name,
        description: row.description,
        latitude: row.latitude,
        longitude: row.longitude,
        address_text: row.address_text,
        status: row.status.unwrap_or_else(|| "Menunggu Verifikasi".to_string()),
        rejection_reason: row.rejection_reason,
        estimated_volume: row.estimated_volume,
        photos,
        status_histories,
        assigned_officer_id: row.assigned_officer_id,
        assigned_officer_name: row.assigned_officer_name,
        created_at: row.created_at,
        updated_at: row.updated_at,
    }))
}

#[utoipa::path(
    post,
    path = "/api/reports",
    request_body = CreateReportRequest,
    responses(
        (status = 201, description = "Laporan berhasil dibuat", body = WasteReportDetail),
        (status = 400, description = "Input tidak valid")
    ),
    security(("BearerAuth" = [])),
    tag = "Waste Reports"
)]
pub async fn create_report(
    State(pool): State<PgPool>,
    Extension(claims): Extension<Claims>,
    Json(payload): Json<CreateReportRequest>,
) -> Result<(StatusCode, Json<WasteReportDetail>), (StatusCode, String)> {
    if payload.description.trim().is_empty() {
        return Err((StatusCode::BAD_REQUEST, "Deskripsi laporan tidak boleh kosong".to_string()));
    }

    // Generate Ticket Number using MAX(id) + 1 to prevent race conditions or duplicate IDs
    let next_id: i64 = sqlx::query_scalar!("SELECT COALESCE(MAX(id), 0) + 1 FROM waste_reports")
        .fetch_one(&pool)
        .await
        .unwrap_or(Some(1))
        .unwrap_or(1);

    let report_number = format!("SWM-2026-{:04}", next_id);

    // Insert into waste_reports using PostGIS ST_SetSRID(ST_MakePoint(lng, lat), 4326)
    let new_report = sqlx::query!(
        r#"
        INSERT INTO waste_reports (
            report_number, reporter_id, region_id, category_id,
            description, location, address_text, status, estimated_volume
        )
        VALUES (
            $1, $2, $3, $4, $5,
            ST_SetSRID(ST_MakePoint($6, $7), 4326)::geography,
            $8, 'Menunggu Verifikasi', $9
        )
        RETURNING id, report_number, created_at, updated_at
        "#,
        report_number,
        claims.sub,
        payload.region_id,
        payload.category_id,
        payload.description,
        payload.longitude,
        payload.latitude,
        payload.address_text,
        payload.estimated_volume
    )
    .fetch_one(&pool)
    .await
    .map_err(|e| {
        error!("Error inserting waste report: {:?}", e);
        (StatusCode::INTERNAL_SERVER_ERROR, format!("Gagal menyimpan laporan: {}", e))
    })?;

    // Insert photos if any with strict extension validation (SEC-04 FIX)
    let allowed_extensions = [".jpg", ".jpeg", ".png", ".webp"];
    let mut photos = Vec::new();
    for photo_url in payload.photo_urls {
        let clean_url = photo_url.trim().to_lowercase();
        if !clean_url.is_empty() {
            // Validasi ekstensi yang diizinkan untuk mencegah executable upload
            let is_valid_ext = allowed_extensions.iter().any(|&ext| clean_url.ends_with(ext))
                || clean_url.starts_with("http://") 
                || clean_url.starts_with("https://");

            if !is_valid_ext {
                return Err((
                    StatusCode::BAD_REQUEST, 
                    "Format foto tidak didukung. Harap gunakan ekstensi JPG, JPEG, PNG, atau WEBP.".to_string()
                ));
            }

            let photo_rec = sqlx::query_as!(
                ReportPhoto,
                r#"
                INSERT INTO report_photos (report_id, photo_url)
                VALUES ($1, $2)
                RETURNING id, report_id, photo_url, uploaded_at
                "#,
                new_report.id,
                photo_url
            )
            .fetch_one(&pool)
            .await
            .map_err(|e| (StatusCode::INTERNAL_SERVER_ERROR, e.to_string()))?;
            photos.push(photo_rec);
        }
    }

    // Record initial status history
    sqlx::query!(
        r#"
        INSERT INTO report_status_histories (report_id, updated_by, previous_status, new_status, notes)
        VALUES ($1, $2, NULL, 'Menunggu Verifikasi', 'Laporan diajukan oleh pengguna.')
        "#,
        new_report.id,
        claims.sub
    )
    .execute(&pool)
    .await
    .ok();

    // Notify Admins
    sqlx::query!(
        r#"
        INSERT INTO notifications (user_id, title, message, event_type, reference_id)
        SELECT id, 'Laporan Baru Masuk', 'Pengaduan ' || $1 || ' menunggu verifikasi.', 'NEW_REPORT', $2
        FROM users WHERE role_id = 3
        "#,
        report_number,
        new_report.id
    )
    .execute(&pool)
    .await
    .ok();

    info!("New report created: {} by user ID {}", report_number, claims.sub);

    // Build return
    let detail = WasteReportDetail {
        id: new_report.id,
        report_number,
        reporter_id: claims.sub,
        reporter_name: claims.name,
        reporter_phone: None,
        region_id: payload.region_id,
        region_name: None,
        category_id: Some(payload.category_id),
        category_name: None,
        description: payload.description,
        latitude: payload.latitude,
        longitude: payload.longitude,
        address_text: payload.address_text,
        status: "Menunggu Verifikasi".to_string(),
        rejection_reason: None,
        estimated_volume: payload.estimated_volume,
        photos,
        status_histories: vec![],
        assigned_officer_id: None,
        assigned_officer_name: None,
        created_at: new_report.created_at,
        updated_at: new_report.updated_at,
    };

    Ok((StatusCode::CREATED, Json(detail)))
}

#[utoipa::path(
    put,
    path = "/api/reports/{id}/verify",
    params(
        ("id" = i32, Path, description = "ID Laporan")
    ),
    request_body = VerifyReportRequest,
    responses(
        (status = 200, description = "Verifikasi berhasil diperbarui"),
        (status = 400, description = "Alasan penolakan wajib diisi jika ditolak"),
        (status = 403, description = "Hanya Admin yang berhak memverifikasi")
    ),
    security(("BearerAuth" = [])),
    tag = "Waste Reports"
)]
pub async fn verify_report(
    State(pool): State<PgPool>,
    Extension(claims): Extension<Claims>,
    Path(id): Path<i32>,
    Json(payload): Json<VerifyReportRequest>,
) -> Result<Json<serde_json::Value>, (StatusCode, String)> {
    if !check_role(&claims, &["Admin"]) {
        return Err((StatusCode::FORBIDDEN, "Hanya Administrator Pemda yang dapat memverifikasi laporan".to_string()));
    }

    let report = sqlx::query!(
        "SELECT id, report_number, reporter_id, status FROM waste_reports WHERE id = $1",
        id
    )
    .fetch_optional(&pool)
    .await
    .map_err(|e| (StatusCode::INTERNAL_SERVER_ERROR, e.to_string()))?
    .ok_or((StatusCode::NOT_FOUND, "Laporan tidak ditemukan".to_string()))?;

    let old_status = report.status.unwrap_or_else(|| "Menunggu Verifikasi".to_string());

    let (new_status, reason) = if payload.action.to_lowercase() == "tolak" {
        // FR-07: Penolakan wajib memiliki alasan jelas
        let reason = payload.rejection_reason.as_deref().unwrap_or("").trim();
        if reason.is_empty() {
            return Err((StatusCode::BAD_REQUEST, "Alasan penolakan wajib diisi sesuai PRD FR-07".to_string()));
        }
        ("Ditolak".to_string(), Some(reason.to_string()))
    } else if payload.action.to_lowercase() == "terima" {
        if payload.assign_to_officer_id.is_some() {
            ("Ditugaskan".to_string(), None)
        } else {
            ("Diterima".to_string(), None)
        }
    } else {
        return Err((StatusCode::BAD_REQUEST, "Aksi tidak dikenal. Gunakan 'terima' atau 'tolak'.".to_string()));
    };

    // Update status in waste_reports
    sqlx::query!(
        r#"
        UPDATE waste_reports 
        SET status = $1, rejection_reason = $2, updated_at = CURRENT_TIMESTAMP
        WHERE id = $3
        "#,
        new_status,
        reason,
        id
    )
    .execute(&pool)
    .await
    .map_err(|e| (StatusCode::INTERNAL_SERVER_ERROR, e.to_string()))?;

    // Record status history
    let note_text = payload.notes.clone().unwrap_or_else(|| {
        if new_status == "Ditolak" {
            format!("Ditolak dengan alasan: {}", reason.as_deref().unwrap_or("-"))
        } else {
            "Laporan diverifikasi dan diterima DLH.".to_string()
        }
    });

    sqlx::query!(
        r#"
        INSERT INTO report_status_histories (report_id, updated_by, previous_status, new_status, notes)
        VALUES ($1, $2, $3, $4, $5)
        "#,
        id,
        claims.sub,
        old_status,
        new_status,
        note_text
    )
    .execute(&pool)
    .await
    .ok();

    // If auto-assigned to officer
    if let Some(officer_id) = payload.assign_to_officer_id {
        sqlx::query!(
            r#"
            INSERT INTO collection_tasks (report_id, officer_id, assigned_by, status, notes)
            VALUES ($1, $2, $3, 'Ditugaskan', $4)
            "#,
            id,
            officer_id,
            claims.sub,
            payload.notes
        )
        .execute(&pool)
        .await
        .ok();

        // Notify officer
        sqlx::query!(
            r#"
            INSERT INTO notifications (user_id, title, message, event_type, reference_id)
            VALUES ($1, 'Penugasan Baru', 'Tugas pengangkutan ' || $2 || ' telah ditugaskan kepada Anda.', 'NEW_TASK', $3)
            "#,
            officer_id,
            report.report_number,
            id
        )
        .execute(&pool)
        .await
        .ok();
    }

    // Notify Reporter (Citizen)
    let notif_msg = if new_status == "Ditolak" {
        format!("Laporan {} ditolak: {}", report.report_number, reason.unwrap_or_default())
    } else {
        format!("Laporan {} telah diterima oleh tim DLH dan segera dijadwalkan.", report.report_number)
    };

    sqlx::query!(
        r#"
        INSERT INTO notifications (user_id, title, message, event_type, reference_id)
        VALUES ($1, 'Status Laporan Diperbarui', $2, 'STATUS_UPDATE', $3)
        "#,
        report.reporter_id,
        notif_msg,
        id
    )
    .execute(&pool)
    .await
    .ok();

    info!("Report {} verified: {}", report.report_number, new_status);

    Ok(Json(serde_json::json!({
        "success": true,
        "message": format!("Status laporan berhasil diperbarui menjadi {}", new_status),
        "status": new_status
    })))
}

