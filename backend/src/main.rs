use std::net::SocketAddr;
use axum::{
    middleware::from_fn_with_state,
    routing::{get, post, put},
    Router,
};
use tower_http::{
    cors::{Any, CorsLayer},
    services::ServeDir,
    trace::TraceLayer,
};
use tracing::info;
use utoipa::OpenApi;
use utoipa_swagger_ui::SwaggerUi;

mod config;
mod db;
mod handlers;
mod middleware;
mod models;
mod openapi;
mod utils;

use config::AppConfig;
use middleware::auth::auth_middleware;
use openapi::ApiDoc;

#[tokio::main]
async fn main() -> Result<(), Box<dyn std::error::Error>> {
    // Inisialisasi logging terstruktur
    tracing_subscriber::fmt()
        .with_env_filter(
            tracing_subscriber::EnvFilter::try_from_default_env()
                .unwrap_or_else(|_| "smart_waste_management_backend=debug,tower_http=debug".into()),
        )
        .init();

    info!("============================================================================");
    info!(" SIPAS KOTA BANDAR LAMPUNG - SMART WASTE MANAGEMENT BACKEND");
    info!(" Peneliti / Pengembang: Novi Rahmadanti (23311115)");
    info!(" Pembimbing: Dr. Erliyan Redy Susanto, M.Kom");
    info!(" Institusi: Universitas Teknokrat Indonesia (Sang Juara)");
    info!(" Teknologi: Rust (Axum, Tokio) + PostgreSQL PostGIS Spatial Engine");
    info!("============================================================================");

    let config = AppConfig::from_env();
    
    // Inisialisasi database pool SQLx
    let pool = db::create_db_pool(&config.database_url, config.database_max_connections)
        .await
        .unwrap_or_else(|err| {
            tracing::warn!("Could not connect to PostgreSQL immediately: {}. Running in demo/standalone mode if needed.", err);
            // Panic or continue depending on runtime
            panic!("Database connection required for production startup: {}", err);
        });

    // CORS Layer - Configured with standard headers & methods for SIPAS web/mobile clients
    let cors = CorsLayer::new()
        .allow_origin(Any) // Catatan produksi: dapat dikonfigurasi ke whitelist domain pemkot / mobile app
        .allow_methods([
            axum::http::Method::GET,
            axum::http::Method::POST,
            axum::http::Method::PUT,
            axum::http::Method::DELETE,
            axum::http::Method::OPTIONS,
        ])
        .allow_headers([
            axum::http::header::AUTHORIZATION,
            axum::http::header::ACCEPT,
            axum::http::header::CONTENT_TYPE,
        ]);

    // Protected API Routes (Memerlukan JWT Bearer Token)
    let protected_routes = Router::new()
        .route("/api/auth/me", get(handlers::auth::get_me))
        .route("/api/dashboard/stats", get(handlers::dashboard::get_dashboard_stats)) // BUG-009 FIX: Dilindungi JWT
        .route("/api/reports", post(handlers::reports::create_report))
        .route("/api/reports/:id/verify", put(handlers::reports::verify_report))
        .route("/api/tasks", get(handlers::tasks::list_tasks))
        .route("/api/tasks/assign", post(handlers::tasks::assign_task))
        .route("/api/tasks/:id/status", put(handlers::tasks::update_task_status))
        .route("/api/schedules", post(handlers::schedules::create_schedule))
        .route("/api/notifications", get(handlers::notifications::list_notifications))
        .route("/api/notifications/:id/read", put(handlers::notifications::mark_notification_read))
        .layer(from_fn_with_state(config.clone(), auth_middleware))
        .with_state(pool.clone());

    // Public API Routes
    let public_routes = Router::new()
        .route("/api/auth/register", post(handlers::auth::register))
        .route("/api/auth/login", post(handlers::auth::login))
        .route("/api/reports", get(handlers::reports::list_reports))
        .route("/api/reports/:id", get(handlers::reports::get_report_detail))
        .route("/api/schedules", get(handlers::schedules::list_schedules))
        .route("/api/waste-banks", get(handlers::waste_banks::list_waste_banks))
        .route("/api/regions", get(handlers::regions::list_regions))
        .route("/api/categories", get(handlers::regions::list_categories))
        .route("/api/officers", get(handlers::regions::list_officers))
        .with_state(pool.clone())
        .with_state(config.clone());

    // Static folder for uploaded photos
    let serve_uploads = ServeDir::new(&config.upload_dir);

    // SEC-06 FIX: Middleware HTTP Security Headers Standar OWASP
    async fn set_security_headers(
        req: axum::extract::Request,
        next: axum::middleware::Next,
    ) -> axum::response::Response {
        let mut res = next.run(req).await;
        let headers = res.headers_mut();
        headers.insert("X-Content-Type-Options", "nosniff".parse().unwrap());
        headers.insert("X-Frame-Options", "DENY".parse().unwrap());
        headers.insert("X-XSS-Protection", "1; mode=block".parse().unwrap());
        headers.insert("Referrer-Policy", "strict-origin-when-cross-origin".parse().unwrap());
        headers.insert(
            "Permissions-Policy",
            "camera=(), microphone=(), geolocation=(self)".parse().unwrap(),
        );
        res
    }

    // Root Router with Swagger UI & OpenAPI Specification
    let app = Router::new()
        .merge(SwaggerUi::new("/swagger-ui").url("/api-docs/openapi.json", ApiDoc::openapi()))
        .nest_service("/uploads", serve_uploads)
        .merge(public_routes)
        .merge(protected_routes)
        .layer(axum::middleware::from_fn(set_security_headers))
        .layer(TraceLayer::new_for_http())
        .layer(cors);

    let addr = SocketAddr::from(([0, 0, 0, 0], config.port));
    info!("🚀 SIPAS Backend Server is running on http://{}", addr);
    info!("📖 OpenAPI Swagger Documentation: http://{}/swagger-ui", addr);

    let listener = tokio::net::TcpListener::bind(addr).await?;
    axum::serve(listener, app).await?;

    Ok(())
}

