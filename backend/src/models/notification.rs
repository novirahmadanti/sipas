use chrono::{DateTime, Utc};
use serde::{Deserialize, Serialize};
use sqlx::FromRow;
use utoipa::ToSchema;

#[derive(Debug, Serialize, Deserialize, FromRow, ToSchema, Clone)]
pub struct Notification {
    pub id: i32,
    pub user_id: i32,
    pub title: String,
    pub message: String,
    pub event_type: Option<String>,
    pub reference_id: Option<i32>,
    pub is_read: Option<bool>,
    pub created_at: Option<DateTime<Utc>>,
}

