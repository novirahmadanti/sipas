use chrono::{DateTime, Utc};
use serde::{Deserialize, Serialize};
use sqlx::FromRow;
use utoipa::ToSchema;

#[derive(Debug, Serialize, Deserialize, FromRow, ToSchema, Clone)]
pub struct WasteReport {
    pub id: i32,
    pub report_number: String,
    pub reporter_id: i32,
    pub region_id: Option<i32>,
    pub category_id: Option<i32>,
    pub description: String,
    pub address_text: Option<String>,
    pub status: String,
    pub rejection_reason: Option<String>,
    pub estimated_volume: Option<String>,
    pub created_at: Option<DateTime<Utc>>,
    pub updated_at: Option<DateTime<Utc>>,
}

#[derive(Debug, Serialize, Deserialize, ToSchema, Clone)]
pub struct WasteReportDetail {
    pub id: i32,
    pub report_number: String,
    pub reporter_id: i32,
    pub reporter_name: String,
    pub reporter_phone: Option<String>,
    pub region_id: Option<i32>,
    pub region_name: Option<String>,
    pub category_id: Option<i32>,
    pub category_name: Option<String>,
    pub description: String,
    pub latitude: f64,
    pub longitude: f64,
    pub address_text: Option<String>,
    pub status: String,
    pub rejection_reason: Option<String>,
    pub estimated_volume: Option<String>,
    pub photos: Vec<ReportPhoto>,
    pub status_histories: Vec<ReportStatusHistoryItem>,
    pub assigned_officer_id: Option<i32>,
    pub assigned_officer_name: Option<String>,
    pub created_at: Option<DateTime<Utc>>,
    pub updated_at: Option<DateTime<Utc>>,
}

#[derive(Debug, Serialize, Deserialize, FromRow, ToSchema, Clone)]
pub struct ReportPhoto {
    pub id: i32,
    pub report_id: i32,
    pub photo_url: String,
    pub uploaded_at: Option<DateTime<Utc>>,
}

#[derive(Debug, Serialize, Deserialize, FromRow, ToSchema, Clone)]
pub struct ReportStatusHistoryItem {
    pub id: i32,
    pub report_id: i32,
    pub updated_by: i32,
    pub updater_name: Option<String>,
    pub previous_status: Option<String>,
    pub new_status: String,
    pub notes: Option<String>,
    pub created_at: Option<DateTime<Utc>>,
}

#[derive(Debug, Deserialize, ToSchema)]
pub struct CreateReportRequest {
    pub category_id: i32,
    pub region_id: Option<i32>,
    pub description: String,
    pub latitude: f64,
    pub longitude: f64,
    pub address_text: Option<String>,
    pub photo_urls: Vec<String>,
    pub estimated_volume: Option<String>,
}

#[derive(Debug, Deserialize, ToSchema)]
pub struct VerifyReportRequest {
    pub action: String, // "terima" (Accept) or "tolak" (Reject)
    pub rejection_reason: Option<String>,
    pub notes: Option<String>,
    pub assign_to_officer_id: Option<i32>, // Optional auto assignment
}

#[derive(Debug, Deserialize, ToSchema)]
pub struct ReportFilterQuery {
    pub status: Option<String>,
    pub region_id: Option<i32>,
    pub category_id: Option<i32>,
    pub search: Option<String>,
    pub limit: Option<i64>,
    pub offset: Option<i64>,
}

