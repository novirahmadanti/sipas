use utoipa::OpenApi;

use crate::{handlers, models};

#[derive(OpenApi)]
#[openapi(
    paths(
        handlers::auth::register,
        handlers::auth::login,
        handlers::auth::get_me,
        handlers::reports::list_reports,
        handlers::reports::get_report_detail,
        handlers::reports::create_report,
        handlers::reports::verify_report,
        handlers::tasks::list_tasks,
        handlers::tasks::assign_task,
        handlers::tasks::update_task_status,
        handlers::schedules::list_schedules,
        handlers::schedules::create_schedule,
        handlers::dashboard::get_dashboard_stats,
        handlers::waste_banks::list_waste_banks,
        handlers::notifications::list_notifications,
        handlers::notifications::mark_notification_read,
        handlers::regions::list_regions,
        handlers::regions::list_categories,
        handlers::regions::list_officers,
    ),
    components(
        schemas(
            models::user::RegisterRequest,
            models::user::LoginRequest,
            models::user::AuthResponse,
            models::user::UserProfileResponse,
            models::report::WasteReportDetail,
            models::report::CreateReportRequest,
            models::report::VerifyReportRequest,
            models::report::ReportPhoto,
            models::report::ReportStatusHistoryItem,
            models::task::CollectionTaskDetail,
            models::task::AssignTaskRequest,
            models::task::UpdateTaskStatusRequest,
            models::task::TaskEvidenceItem,
            models::schedule::WasteScheduleDetail,
            models::schedule::CreateScheduleRequest,
            models::dashboard::DashboardStatsResponse,
            models::dashboard::CategoryStat,
            models::dashboard::RegionStat,
            models::dashboard::OfficerStat,
            models::waste_bank::WasteBankDetail,
            models::waste_bank::RecyclableMaterial,
            models::notification::Notification,
            models::region::Region,
            models::category::WasteCategory,
            handlers::regions::OfficerInfo,
        )
    ),
    tags(
        (name = "Authentication", description = "Endpoints login, registrasi, dan sesi pengguna"),
        (name = "Waste Reports", description = "Pengaduan tumpukan sampah masyarakat & verifikasi"),
        (name = "Collection Tasks", description = "Penugasan & pelaporan bukti petugas lapangan"),
        (name = "Waste Schedules", description = "Jadwal ritase armada kebersihan per wilayah"),
        (name = "Dashboard & Analytics", description = "Statistik KPI operasional dan eksekutif pimpinan"),
        (name = "Waste Banks & Recycling", description = "Direktori Bank Sampah dan katalog harga daur ulang"),
        (name = "Notifications", description = "Pemberitahuan perubahan status & penugasan"),
        (name = "Master Data", description = "Data referensi wilayah, kategori sampah, dan petugas")
    ),
    info(
        title = "SIPAS Kota Bandar Lampung - Smart Waste Management API",
        version = "1.0.0",
        description = "REST API Backend berbasis Rust Axum & PostgreSQL PostGIS. Dikembangkan untuk SIPAS (Smart Waste Management) Kota Bandar Lampung berdasarkan PRD Tahun 2026 oleh Novi Rahmadanti (23311115) & Dr. Erliyan Redy Susanto, M.Kom - Universitas Teknokrat Indonesia.",
        contact(
            name = "Novi Rahmadanti & Dr. Erliyan Redy Susanto, M.Kom",
            email = "23311115@teknokrat.ac.id",
            url = "https://teknokrat.ac.id"
        ),
        license(
            name = "Proprietary",
            url = "https://bandarlampungkota.go.id"
        )
    )
)]
pub struct ApiDoc;

