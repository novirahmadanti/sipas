use axum::{
    extract::{Path, State},
    http::StatusCode,
    response::Json,
};
use sqlx::PgPool;

use crate::models::waste_bank::{RecyclableMaterial, WasteBankDetail};

#[utoipa::path(
    get,
    path = "/api/waste-banks",
    responses(
        (status = 200, description = "Daftar Bank Sampah & Material Daur Ulang", body = Vec<WasteBankDetail>)
    ),
    tag = "Waste Banks & Recycling"
)]
pub async fn list_waste_banks(
    State(pool): State<PgPool>,
) -> Result<Json<Vec<WasteBankDetail>>, (StatusCode, String)> {
    let rows = sqlx::query!(
        r#"
        SELECT 
            wb.id, wb.name, wb.address, wb.region_id, rg.name as region_name,
            ST_Y(wb.location::geometry) as latitude,
            ST_X(wb.location::geometry) as longitude,
            wb.contact, wb.operating_hours, wb.description, wb.is_active
        FROM waste_banks wb
        LEFT JOIN regions rg ON wb.region_id = rg.id
        WHERE wb.is_active = TRUE
        ORDER BY wb.name ASC
        "#
    )
    .fetch_all(&pool)
    .await
    .map_err(|e| (StatusCode::INTERNAL_SERVER_ERROR, e.to_string()))?;

    let mut results = Vec::new();

    for row in rows {
        let bank_id = row.id;
        let materials = sqlx::query_as!(
            RecyclableMaterial,
            r#"
            SELECT id, waste_bank_id, material_name, category, 
                   price_per_kg::float8 as price_per_kg, unit, description, is_accepted
            FROM recyclable_materials
            WHERE waste_bank_id = $1 AND is_accepted = TRUE
            ORDER BY category ASC, material_name ASC
            "#,
            bank_id
        )
        .fetch_all(&pool)
        .await
        .unwrap_or_default();

        results.push(WasteBankDetail {
            id: row.id,
            name: row.name,
            address: row.address,
            region_id: row.region_id,
            region_name: row.region_name,
            latitude: row.latitude,
            longitude: row.longitude,
            contact: row.contact,
            operating_hours: row.operating_hours,
            description: row.description,
            is_active: row.is_active.unwrap_or(true),
            materials,
        });
    }

    Ok(Json(results))
}

