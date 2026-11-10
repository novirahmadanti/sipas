use axum::{
    extract::{Request, State},
    http::{header::AUTHORIZATION, StatusCode},
    middleware::Next,
    response::Response,
};
use crate::{config::AppConfig, utils::jwt::{verify_jwt, Claims}};

#[derive(Clone)]
pub struct AuthContext {
    pub claims: Claims,
}

pub async fn auth_middleware(
    State(config): State<AppConfig>,
    mut req: Request,
    next: Next,
) -> Result<Response, StatusCode> {
    let auth_header = req
        .headers()
        .get(AUTHORIZATION)
        .and_then(|h| h.to_str().ok());

    let token = match auth_header {
        Some(header) if header.starts_with("Bearer ") => &header[7..],
        _ => return Err(StatusCode::UNAUTHORIZED),
    };

    match verify_jwt(token, &config.jwt_secret) {
        Ok(claims) => {
            req.extensions_mut().insert(claims);
            Ok(next.run(req).await)
        }
        Err(_) => Err(StatusCode::UNAUTHORIZED),
    }
}

pub fn check_role(claims: &Claims, allowed_roles: &[&str]) -> bool {
    allowed_roles.contains(&claims.role_name.as_str())
}

