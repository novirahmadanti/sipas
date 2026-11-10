use std::env;

#[derive(Clone, Debug)]
pub struct AppConfig {
    pub host: String,
    pub port: u16,
    pub database_url: String,
    pub database_max_connections: u32,
    pub jwt_secret: String,
    pub jwt_expiration_hours: i64,
    pub upload_dir: String,
    pub cors_origin: String,
}

impl AppConfig {
    pub fn from_env() -> Self {
        dotenvy::dotenv().ok();

        Self {
            host: env::var("HOST").unwrap_or_else(|_| "0.0.0.0".to_string()),
            port: env::var("PORT")
                .unwrap_or_else(|_| "8080".to_string())
                .parse::<u16>()
                .unwrap_or(8080),
            database_url: env::var("DATABASE_URL").unwrap_or_else(|_| {
                "postgres://postgres:postgres@localhost:5432/smart_waste_db".to_string()
            }),
            database_max_connections: env::var("DATABASE_MAX_CONNECTIONS")
                .unwrap_or_else(|_| "20".to_string())
                .parse::<u32>()
                .unwrap_or(20),
            jwt_secret: env::var("JWT_SECRET").unwrap_or_else(|_| {
                let env_mode = env::var("ENVIRONMENT").unwrap_or_else(|_| "development".to_string());
                if env_mode == "production" {
                    panic!("CRITICAL SECURITY ERROR: JWT_SECRET environment variable MUST be explicitly defined in production!");
                }
                eprintln!("[SECURITY WARNING] Menggunakan development fallback JWT secret. Set JWT_SECRET di file .env untuk keamanan produksi!");
                "sipas_bandar_lampung_secret_key_2026_super_secure_uti_novi_rahmadanti".to_string()
            }),
            jwt_expiration_hours: env::var("JWT_EXPIRATION_HOURS")
                .unwrap_or_else(|_| "24".to_string())
                .parse::<i64>()
                .unwrap_or(24),
            upload_dir: env::var("UPLOAD_DIR").unwrap_or_else(|_| "./uploads".to_string()),
            cors_origin: env::var("CORS_ORIGIN").unwrap_or_else(|_| "*".to_string()),
        }
    }
}

