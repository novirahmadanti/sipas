use serde::{Deserialize, Serialize};
use sqlx::FromRow;
use utoipa::ToSchema;

#[derive(Debug, Serialize, Deserialize, FromRow, ToSchema, Clone)]
pub struct WasteBank {
    pub id: i32,
    pub name: String,
    pub address: String,
    pub region_id: Option<i32>,
    pub contact: Option<String>,
    pub operating_hours: Option<String>,
    pub description: Option<String>,
    pub is_active: Option<bool>,
}

#[derive(Debug, Serialize, Deserialize, ToSchema, Clone)]
pub struct WasteBankDetail {
    pub id: i32,
    pub name: String,
    pub address: String,
    pub region_id: Option<i32>,
    pub region_name: Option<String>,
    pub latitude: Option<f64>,
    pub longitude: Option<f64>,
    pub contact: Option<String>,
    pub operating_hours: Option<String>,
    pub description: Option<String>,
    pub is_active: bool,
    pub materials: Vec<RecyclableMaterial>,
}

#[derive(Debug, Serialize, Deserialize, FromRow, ToSchema, Clone)]
pub struct RecyclableMaterial {
    pub id: i32,
    pub waste_bank_id: Option<i32>,
    pub material_name: String,
    pub category: String,
    pub price_per_kg: f64,
    pub unit: String,
    pub description: Option<String>,
    pub is_accepted: Option<bool>,
}

