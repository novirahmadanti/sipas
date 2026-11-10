use chrono::{DateTime, Utc};
use serde::{Deserialize, Serialize};
use sqlx::FromRow;
use utoipa::ToSchema;

#[derive(Debug, Serialize, Deserialize, FromRow, ToSchema, Clone)]
pub struct CollectionTask {
    pub id: i32,
    pub schedule_id: Option<i32>,
    pub report_id: i32,
    pub officer_id: i32,
    pub assigned_by: i32,
    pub status: String,
    pub notes: Option<String>,
    pub assigned_at: Option<DateTime<Utc>>,
    pub completed_at: Option<DateTime<Utc>>,
}

#[derive(Debug, Serialize, Deserialize, ToSchema, Clone)]
pub struct CollectionTaskDetail {
    pub id: i32,
    pub report_id: i32,
    pub report_number: String,
    pub report_description: String,
    pub category_name: String,
    pub region_name: String,
    pub address_text: Option<String>,
    pub latitude: f64,
    pub longitude: f64,
    pub officer_id: i32,
    pub officer_name: String,
    pub assigned_by_name: String,
    pub status: String,
    pub notes: Option<String>,
    pub report_photos: Vec<String>,
    pub evidences: Vec<TaskEvidenceItem>,
    pub assigned_at: Option<DateTime<Utc>>,
    pub completed_at: Option<DateTime<Utc>>,
}

#[derive(Debug, Serialize, Deserialize, FromRow, ToSchema, Clone)]
pub struct TaskEvidenceItem {
    pub id: i32,
    pub task_id: i32,
    pub photo_before: Option<String>,
    pub photo_after: String,
    pub volume_collected: Option<String>,
    pub notes: Option<String>,
    pub uploaded_at: Option<DateTime<Utc>>,
}

#[derive(Debug, Deserialize, ToSchema)]
pub struct AssignTaskRequest {
    pub report_id: i32,
    pub officer_id: i32,
    pub schedule_id: Option<i32>,
    pub notes: Option<String>,
}

#[derive(Debug, Deserialize, ToSchema)]
pub struct UpdateTaskStatusRequest {
    pub status: String, // "Dalam Proses" or "Selesai"
    pub notes: Option<String>,
    pub photo_before: Option<String>,
    pub photo_after: Option<String>,
    pub volume_collected: Option<String>,
}

