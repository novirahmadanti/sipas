# ============================================================================
# MULTI-STAGE DOCKERFILE FOR RUST AXUM BACKEND
# ============================================================================

# Stage 1: Build binary using official Rust image
FROM rust:1.78-slim-bookworm as builder

WORKDIR /usr/src/app

# Install build dependencies
RUN apt-get update && apt-get install -y pkg-config libssl-dev && rm -rf /var/lib/apt/lists/*

# Copy dependency manifests
COPY Cargo.toml ./

# Dummy main to cache dependencies
RUN mkdir src && echo "fn main() {}" > src/main.rs
RUN cargo build --release
RUN rm -f target/release/deps/smart_waste_management_backend*

# Copy actual source code
COPY src ./src

# Build production binary
RUN cargo build --release

# Stage 2: Runtime image (ultra-lean debian/alpine)
FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y ca-certificates libssl3 && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copy binary from builder
COPY --from=builder /usr/src/app/target/release/smart-waste-management-backend /app/sipas-backend

# Create uploads directory
RUN mkdir -p /app/uploads

EXPOSE 8080

CMD ["/app/sipas-backend"]

