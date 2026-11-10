use axum::{
    extract::{Query, State},
    http::StatusCode,
    response::Json,
    Extension,
};
use sqlx::PgPool;
use tracing::error;

use crate::{
    middleware::auth::check_role,
    models::schedule::{CreateScheduleRequest, WasteScheduleDetail},
    utils::jwt::Claims,
};

#[derive(serde::Deserialize)]
pub struct ScheduleFilterQuery {
    pub region_id: Option<i32>,
}

#[utoipa::path(
    get,
    path = "/api/schedules",
    params(
        ("region_id" = Option<i32>, Query, description = "Filter jadwal berdasarkan wilayah/kecamatan")
    ),
    responses(
        (status = 200, description = "Daftar Jadwal Pengangkutan", body = Vec<WasteScheduleDetail>)
    ),
    tag = "Waste Schedules"
)]
pub async fn list_schedules(
    State(pool): State<PgPool>,
    Query(params): Query<ScheduleFilterQuery>,
) -> Result<Json<Vec<WasteScheduleDetail>>, (StatusCode, String)> {
    let mut query = String::from(
        r#"
        SELECT 
            s.id, s.region_id, rg.name as region_name,
            s.pickup_date, s.shift_time, s.route_description, s.fleet_type,
            u.name as creator_name, s.created_at
        FROM waste_schedules s
        JOIN regions rg ON s.region_id = rg.id
        JOIN users u ON s.created_by = u.id
        WHERE 1=1
        "#,
    );

    if let Some(rid) = params.region_id {
        query.push_str(&format!(" AND s.region_id = {}", rid));
    }

    query.push_str(" ORDER BY s.pickup_date ASC, s.shift_time ASC LIMIT 50");

    let rows = sqlx::query(&query)
        .fetch_all(&pool)
        .await
        .map_err(|e| {
            error!("Error fetching schedules: {:?}", e);
            (StatusCode::INTERNAL_SERVER_ERROR, "Gagal mengambil jadwal pengangkutan".to_string())
        })?;

    use sqlx::Row;
    let schedules = rows
        .into_iter()
        .map(|r| WasteScheduleDetail {
            id: r.get("id"),
            region_id: r.get("region_id"),
            region_name: r.get("region_name"),
            pickup_date: r.get("pickup_date"),
            shift_time: r.get("shift_time"),
            route_description: r.get("route_description"),
            fleet_type: r.get("fleet_type"),
            creator_name: r.get("creator_name"),
            created_at: r.get("created_at"),
        })
        .collect();

    Ok(Json(schedules))
}

#[utoipa::path(
    post,
    path = "/api/schedules",
    request_body = CreateScheduleRequest,
    responses(
        (status = 201, description = "Jadwal berhasil ditambahkan"),
        (status = 403, description = "Hanya Admin yang berhak mengelola jadwal")
    ),
    security(("BearerAuth" = [])),
    tag = "Waste Schedules"
)]
pub async fn create_schedule(
    State(pool): State<PgPool>,
    Extension(claims): Extension<Claims>,
    Json(payload): Json<CreateScheduleRequest>,
) -> Result<(StatusCode, Json<serde_json::Value>), (StatusCode, String)> {
    if !check_role(&claims, &["Admin"]) {
        return Err((StatusCode::FORBIDDEN, "Hanya Administrator Pemda yang berhak menambah jadwal".to_string()));
    }

    let res = sqlx::query!(
        r#"
        INSERT INTO waste_schedules (region_id, pickup_date, shift_time, route_description, fleet_type, created_by)
        VALUES ($1, $2, $3, $4, $5, $6)
        RETURNING id
        "#,
        payload.region_id,
        payload.pickup_date,
        payload.shift_time,
        payload.route_description,
        payload.fleet_type.unwrap_or_else(|| "Dump Truck".to_string()),
        claims.sub
    )
    .fetch_one(&pool)
    .await
    .map_err(|e| (StatusCode::INTERNAL_SERVER_ERROR, e.to_string()))?;

    Ok((
        StatusCode::CREATED,
        Json(serde_json::json!({
            "success": true,
            "schedule_id": res.id,
            "message": "Jadwal pengangkutan berhasil ditambahkan"
        })),
    ))
}

