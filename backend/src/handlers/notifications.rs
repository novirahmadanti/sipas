use axum::{
    extract::{Path, State},
    http::StatusCode,
    response::Json,
    Extension,
};
use sqlx::PgPool;

use crate::{models::notification::Notification, utils::jwt::Claims};

#[utoipa::path(
    get,
    path = "/api/notifications",
    responses(
        (status = 200, description = "Daftar Notifikasi Pengguna", body = Vec<Notification>)
    ),
    security(("BearerAuth" = [])),
    tag = "Notifications"
)]
pub async fn list_notifications(
    State(pool): State<PgPool>,
    Extension(claims): Extension<Claims>,
) -> Result<Json<Vec<Notification>>, (StatusCode, String)> {
    let notifs = sqlx::query_as!(
        Notification,
        r#"
        SELECT id, user_id, title, message, event_type, reference_id, is_read, created_at
        FROM notifications
        WHERE user_id = $1
        ORDER BY created_at DESC
        LIMIT 50
        "#,
        claims.sub
    )
    .fetch_all(&pool)
    .await
    .map_err(|e| (StatusCode::INTERNAL_SERVER_ERROR, e.to_string()))?;

    Ok(Json(notifs))
}

#[utoipa::path(
    put,
    path = "/api/notifications/{id}/read",
    params(
        ("id" = i32, Path, description = "ID Notifikasi")
    ),
    responses(
        (status = 200, description = "Notifikasi ditandai telah dibaca")
    ),
    security(("BearerAuth" = [])),
    tag = "Notifications"
)]
pub async fn mark_notification_read(
    State(pool): State<PgPool>,
    Extension(claims): Extension<Claims>,
    Path(id): Path<i32>,
) -> Result<Json<serde_json::Value>, (StatusCode, String)> {
    sqlx::query!(
        "UPDATE notifications SET is_read = TRUE WHERE id = $1 AND user_id = $2",
        id,
        claims.sub
    )
    .execute(&pool)
    .await
    .map_err(|e| (StatusCode::INTERNAL_SERVER_ERROR, e.to_string()))?;

    Ok(Json(serde_json::json!({
        "success": true
    })))
}

