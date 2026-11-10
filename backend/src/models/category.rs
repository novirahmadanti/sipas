use serde::{Deserialize, Serialize};
use sqlx::FromRow;
use utoipa::ToSchema;

#[derive(Debug, Serialize, Deserialize, FromRow, ToSchema, Clone)]
pub struct WasteCategory {
    pub id: i32,
    pub name: String,
    pub code: String,
    pub description: Option<String>,
    pub is_recyclable: Option<bool>,
}

