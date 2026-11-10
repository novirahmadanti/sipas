use chrono::{DateTime, NaiveDate, Utc};
use serde::{Deserialize, Serialize};
use sqlx::FromRow;
use utoipa::ToSchema;

#[derive(Debug, Serialize, Deserialize, FromRow, ToSchema, Clone)]
pub struct WasteSchedule {
    pub id: i32,
    pub region_id: i32,
    pub pickup_date: NaiveDate,
    pub shift_time: String,
    pub route_description: Option<String>,
    pub fleet_type: Option<String>,
    pub created_by: i32,
    pub created_at: Option<DateTime<Utc>>,
}

#[derive(Debug, Serialize, Deserialize, ToSchema, Clone)]
pub struct WasteScheduleDetail {
    pub id: i32,
    pub region_id: i32,
    pub region_name: String,
    pub pickup_date: NaiveDate,
    pub shift_time: String,
    pub route_description: Option<String>,
    pub fleet_type: Option<String>,
    pub creator_name: String,
    pub created_at: Option<DateTime<Utc>>,
}

#[derive(Debug, Deserialize, ToSchema)]
pub struct CreateScheduleRequest {
    pub region_id: i32,
    pub pickup_date: NaiveDate,
    pub shift_time: String,
    pub route_description: Option<String>,
    pub fleet_type: Option<String>,
}

