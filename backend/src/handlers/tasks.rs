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
    models::task::{
        AssignTaskRequest, CollectionTaskDetail, TaskEvidenceItem, UpdateTaskStatusRequest,
    },
    utils::jwt::Claims,
};

#[derive(serde::Deserialize)]
pub struct TaskFilterQuery {
    pub officer_id: Option<i32>,
    pub status: Option<String>,
}

#[utoipa::path(
    get,
    path = "/api/tasks",
    params(
        ("status" = Option<String>, Query, description = "Filter status tugas ('Ditugaskan', 'Dalam Proses', 'Selesai')")
    ),
    responses(
        (status = 200, description = "Daftar Tugas Pengangkutan", body = Vec<CollectionTaskDetail>)
    ),
    security(("BearerAuth" = [])),
    tag = "Collection Tasks"
)]
pub async fn list_tasks(
    State(pool): State<PgPool>,
    Extension(claims): Extension<Claims>,
    Query(params): Query<TaskFilterQuery>,
) -> Result<Json<Vec<CollectionTaskDetail>>, (StatusCode, String)> {
    let mut query = String::from(
        r#"
        SELECT 
            t.id, t.report_id, r.report_number, r.description as report_description,
            wc.name as category_name, rg.name as region_name,
            r.address_text,
            ST_Y(r.location::geometry) as latitude,
            ST_X(r.location::geometry) as longitude,
            t.officer_id, uo.name as officer_name,
            ua.name as assigned_by_name,
            t.status, t.notes,
            t.assigned_at, t.completed_at
        FROM collection_tasks t
        JOIN waste_reports r ON t.report_id = r.id
        JOIN users uo ON t.officer_id = uo.id
        JOIN users ua ON t.assigned_by = ua.id
        LEFT JOIN regions rg ON r.region_id = rg.id
        LEFT JOIN waste_categories wc ON r.category_id = wc.id
        WHERE 1=1
        "#,
    );

    let mut conditions = Vec::new();

    // If Petugas, restrict strictly to their own tasks (FR-05)
    if claims.role_name == "Petugas" {
        conditions.push(format!("t.officer_id = {}", claims.sub));
    } else if let Some(oid) = params.officer_id {
        conditions.push(format!("t.officer_id = {}", oid));
    }

    if let Some(ref st) = params.status {
        if !st.trim().is_empty() && st != "Semua" {
            conditions.push(format!("t.status = '{}'", st.replace('\'', "''")));
        }
    }

    if !conditions.is_empty() {
        query.push_str(" AND ");
        query.push_str(&conditions.join(" AND "));
    }

    query.push_str(" ORDER BY t.assigned_at DESC");

    let rows = sqlx::query(&query)
        .fetch_all(&pool)
        .await
        .map_err(|e| {
            error!("Error loading tasks: {:?}", e);
            (StatusCode::INTERNAL_SERVER_ERROR, "Gagal memuat daftar tugas".to_string())
        })?;

    use sqlx::Row;
    let mut results = Vec::new();

    for row in rows {
        let task_id: i32 = row.get("id");
        let report_id: i32 = row.get("report_id");

        // Photos of report
        let report_photos = sqlx::query_scalar!(
            "SELECT photo_url FROM report_photos WHERE report_id = $1",
            report_id
        )
        .fetch_all(&pool)
        .await
        .unwrap_or_default();

        // Evidences
        let evidences = sqlx::query_as!(
            TaskEvidenceItem,
            r#"
            SELECT id, task_id, photo_before, photo_after, volume_collected, notes, uploaded_at
            FROM task_evidences
            WHERE task_id = $1
            ORDER BY uploaded_at ASC
            "#,
            task_id
        )
        .fetch_all(&pool)
        .await
        .unwrap_or_default();

        results.push(CollectionTaskDetail {
            id: task_id,
            report_id,
            report_number: row.get("report_number"),
            report_description: row.get("report_description"),
            category_name: row.get::<Option<String>, _>("category_name").unwrap_or_else(|| "Umum".to_string()),
            region_name: row.get::<Option<String>, _>("region_name").unwrap_or_else(|| "Bandar Lampung".to_string()),
            address_text: row.get("address_text"),
            latitude: row.get("latitude"),
            longitude: row.get("longitude"),
            officer_id: row.get("officer_id"),
            officer_name: row.get("officer_name"),
            assigned_by_name: row.get("assigned_by_name"),
            status: row.get("status"),
            notes: row.get("notes"),
            report_photos,
            evidences,
            assigned_at: row.get("assigned_at"),
            completed_at: row.get("completed_at"),
        });
    }

    Ok(Json(results))
}

#[utoipa::path(
    post,
    path = "/api/tasks/assign",
    request_body = AssignTaskRequest,
    responses(
        (status = 201, description = "Tugas berhasil dialokasikan"),
        (status = 403, description = "Hanya Admin yang berhak menugaskan")
    ),
    security(("BearerAuth" = [])),
    tag = "Collection Tasks"
)]
pub async fn assign_task(
    State(pool): State<PgPool>,
    Extension(claims): Extension<Claims>,
    Json(payload): Json<AssignTaskRequest>,
) -> Result<(StatusCode, Json<serde_json::Value>), (StatusCode, String)> {
    if !check_role(&claims, &["Admin"]) {
        return Err((StatusCode::FORBIDDEN, "Hanya Administrator Pemda yang berhak menugaskan petugas".to_string()));
    }

    let report = sqlx::query!(
        "SELECT id, report_number, status, reporter_id FROM waste_reports WHERE id = $1",
        payload.report_id
    )
    .fetch_optional(&pool)
    .await
    .map_err(|e| (StatusCode::INTERNAL_SERVER_ERROR, e.to_string()))?
    .ok_or((StatusCode::NOT_FOUND, "Laporan tidak ditemukan".to_string()))?;

    // Create task
    let task = sqlx::query!(
        r#"
        INSERT INTO collection_tasks (schedule_id, report_id, officer_id, assigned_by, status, notes)
        VALUES ($1, $2, $3, $4, 'Ditugaskan', $5)
        RETURNING id
        "#,
        payload.schedule_id,
        payload.report_id,
        payload.officer_id,
        claims.sub,
        payload.notes
    )
    .fetch_one(&pool)
    .await
    .map_err(|e| (StatusCode::INTERNAL_SERVER_ERROR, format!("Gagal membuat penugasan: {}", e)))?;

    // Update report status to Ditugaskan
    sqlx::query!(
        "UPDATE waste_reports SET status = 'Ditugaskan', updated_at = CURRENT_TIMESTAMP WHERE id = $1",
        payload.report_id
    )
    .execute(&pool)
    .await
    .ok();

    // Record status history
    sqlx::query!(
        r#"
        INSERT INTO report_status_histories (report_id, updated_by, previous_status, new_status, notes)
        VALUES ($1, $2, $3, 'Ditugaskan', $4)
        "#,
        payload.report_id,
        claims.sub,
        report.status,
        payload.notes.as_deref().unwrap_or("Ditugaskan oleh Admin.")
    )
    .execute(&pool)
    .await
    .ok();

    // Notify Officer
    sqlx::query!(
        r#"
        INSERT INTO notifications (user_id, title, message, event_type, reference_id)
        VALUES ($1, 'Penugasan Baru', 'Anda ditugaskan membersihkan laporan ' || $2, 'NEW_TASK', $3)
        "#,
        payload.officer_id,
        report.report_number,
        payload.report_id
    )
    .execute(&pool)
    .await
    .ok();

    info!("Task {} assigned for report {}", task.id, report.report_number);

    Ok((StatusCode::CREATED, Json(serde_json::json!({
        "success": true,
        "task_id": task.id,
        "message": "Petugas kebersihan berhasil ditugaskan"
    }))))
}

#[utoipa::path(
    put,
    path = "/api/tasks/{id}/status",
    params(
        ("id" = i32, Path, description = "ID Tugas")
    ),
    request_body = UpdateTaskStatusRequest,
    responses(
        (status = 200, description = "Status tugas berhasil diperbarui"),
        (status = 400, description = "Bukti foto selesai wajib disertakan"),
        (status = 403, description = "Akses ditolak")
    ),
    security(("BearerAuth" = [])),
    tag = "Collection Tasks"
)]
pub async fn update_task_status(
    State(pool): State<PgPool>,
    Extension(claims): Extension<Claims>,
    Path(id): Path<i32>,
    Json(payload): Json<UpdateTaskStatusRequest>,
) -> Result<Json<serde_json::Value>, (StatusCode, String)> {
    let task = sqlx::query!(
        r#"
        SELECT t.id, t.report_id, t.officer_id, t.status, r.report_number, r.reporter_id
        FROM collection_tasks t
        JOIN waste_reports r ON t.report_id = r.id
        WHERE t.id = $1
        "#,
        id
    )
    .fetch_optional(&pool)
    .await
    .map_err(|e| (StatusCode::INTERNAL_SERVER_ERROR, e.to_string()))?
    .ok_or((StatusCode::NOT_FOUND, "Tugas tidak ditemukan".to_string()))?;

    // Check officer ownership unless Admin
    if claims.role_name == "Petugas" && task.officer_id != claims.sub {
        return Err((StatusCode::FORBIDDEN, "Anda tidak berhak memperbarui tugas petugas lain (FR-05)".to_string()));
    }

    let is_completed = payload.status == "Selesai";

    // FR-06 & Acceptance criteria: Foto sesudah wajib jika selesai
    if is_completed && payload.photo_after.as_deref().unwrap_or("").trim().is_empty() {
        return Err((StatusCode::BAD_REQUEST, "Foto bukti sesudah pembersihan wajib diunggah untuk status Selesai".to_string()));
    }

    let completed_at = if is_completed { Some(Utc::now()) } else { None };

    // Update task
    sqlx::query!(
        r#"
        UPDATE collection_tasks
        SET status = $1, completed_at = $2, notes = COALESCE($3, notes)
        WHERE id = $4
        "#,
        payload.status,
        completed_at,
        payload.notes,
        id
    )
    .execute(&pool)
    .await
    .map_err(|e| (StatusCode::INTERNAL_SERVER_ERROR, e.to_string()))?;

    // Update parent report
    let report_status = if is_completed { "Selesai" } else { "Dalam Proses" };
    sqlx::query!(
        "UPDATE waste_reports SET status = $1, updated_at = CURRENT_TIMESTAMP WHERE id = $2",
        report_status,
        task.report_id
    )
    .execute(&pool)
    .await
    .ok();

    // Insert evidence if provided
    if let Some(ref photo_after) = payload.photo_after {
        if !photo_after.trim().is_empty() {
            sqlx::query!(
                r#"
                INSERT INTO task_evidences (task_id, photo_before, photo_after, volume_collected, notes)
                VALUES ($1, $2, $3, $4, $5)
                "#,
                id,
                payload.photo_before,
                photo_after,
                payload.volume_collected,
                payload.notes
            )
            .execute(&pool)
            .await
            .ok();
        }
    }

    // Insert history
    sqlx::query!(
        r#"
        INSERT INTO report_status_histories (report_id, updated_by, previous_status, new_status, notes)
        VALUES ($1, $2, $3, $4, $5)
        "#,
        task.report_id,
        claims.sub,
        task.status,
        report_status,
        payload.notes.as_deref().unwrap_or("Pembaruan progres oleh petugas lapangan.")
    )
    .execute(&pool)
    .await
    .ok();

    // Notify Reporter (Citizen)
    let notif_msg = if is_completed {
        format!("Kabar baik! Laporan {} di lingkungan Anda telah selesai dibersihkan oleh petugas.", task.report_number)
    } else {
        format!("Petugas sedang dalam proses menangani laporan {}.", task.report_number)
    };

    sqlx::query!(
        r#"
        INSERT INTO notifications (user_id, title, message, event_type, reference_id)
        VALUES ($1, 'Progres Pengangkutan', $2, 'STATUS_UPDATE', $3)
        "#,
        task.reporter_id,
        notif_msg,
        task.report_id
    )
    .execute(&pool)
    .await
    .ok();

    info!("Task {} updated to {}", id, payload.status);

    Ok(Json(serde_json::json!({
        "success": true,
        "message": format!("Tugas berhasil diperbarui menjadi {}", payload.status)
    })))
}

