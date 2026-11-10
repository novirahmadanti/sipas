# PANDUAN DEPLOYMENT & INSTALASI SISTEM
## SMART WASTE MANAGEMENT SYSTEM (SIPAS KOTA BANDAR LAMPUNG)

**Product Requirement Document (PRD) Versi 1.0 - Tahun 2026**  
**Penyusun:** Novi Rahmadanti (NPM: 23311115)  
**Dosen Pembimbing:** Dr. Erliyan Redy Susanto, M.Kom  
**Institusi:** Universitas Teknokrat Indonesia  

---

## 1. STRUKTUR PROYEK

```
PRD SKILL/
├── backend/                  # REST API Backend Rust (Axum, Tokio, SQLx)
│   ├── Cargo.toml            # Dependensi Rust
│   ├── Dockerfile            # Multi-stage production container
│   ├── src/                  # Source code modul API, models, handlers, middleware
│   └── .env.example          # Template konfigurasi environment
├── database/                 # Skrip Skema & Seed PostGIS
│   ├── 01_schema.sql         # 11 Tabel relasional + PostGIS spatial index
│   └── 02_seed.sql           # Data awal Kota Bandar Lampung & 4 Role
├── frontend/                 # Web Responsive SIPAS Civic Design
│   ├── index.html            # Aplikasi Single-Page interaktif (Tailwind v3)
│   ├── vercel.json           # Konfigurasi deployment hosting Vercel
│   └── assets/               # Logo resmi Pemkot & Teknokrat
├── mobile_flutter/           # Aplikasi Mobile Multiplatform (Android & iOS)
│   ├── pubspec.yaml          # Dependensi Flutter
│   └── lib/                  # Clean Architecture modul Flutter
├── docs/                     # Dokumentasi Arsitektur, DB, & API
├── docker-compose.yml        # Orchestration PostgreSQL PostGIS & Backend
└── README.md                 # Dokumentasi umum
```

---

## 2. DEPLOYMENT DATABASE (POSTGRESQL + POSTGIS)

### 2.1 Menggunakan Docker Compose (Rekomendasi Cepat)
Jalankan perintah berikut di root direktori proyek:
```bash
docker-compose up -d postgres-postgis
```
Docker akan secara otomatis:
1. Menjalankan *image* resmi `postgis/postgis:15-3.3-alpine`.
2. Mengeksekusi `database/01_schema.sql` untuk membuat ekstensi PostGIS, 11 tabel, konstrain integritas, dan indeks spasial GiST.
3. Mengeksekusi `database/02_seed.sql` untuk mengisikan data awal kecamatan Kota Bandar Lampung, kategori sampah, akun demo 4 peran, dan laporan contoh.

### 2.2 Migrasi Manual ke PostgreSQL Server Mandiri
Jika menggunakan server PostgreSQL yang sudah terpasang:
```bash
psql -U postgres -h localhost -d smart_waste_db -f database/01_schema.sql
psql -U postgres -h localhost -d smart_waste_db -f database/02_seed.sql
```

---

## 3. DEPLOYMENT BACKEND RUST (AXUM)

### 3.1 Prasyarat
- Rust Toolchain versi 1.75 atau lebih baru (`rustup`, `cargo`)
- Driver PostgreSQL terhubung

### 3.2 Menjalankan Backend Secara Lokal
1. Masuk ke direktori `backend/`:
   ```bash
   cd backend
   cp .env.example .env
   ```
2. Sesuaikan nilai `DATABASE_URL` pada berkas `.env`:
   ```env
   PORT=8080
   DATABASE_URL=postgres://postgres:postgrespassword@localhost:5432/smart_waste_db
   JWT_SECRET=sipas_bandar_lampung_secret_key_2026_super_secure_uti_novi_rahmadanti
   ```
3. Kompilasi dan jalankan backend:
   ```bash
   cargo run --release
   ```
4. Buka dokumentasi Swagger UI interaktif pada peramban web:  
   `http://localhost:8080/swagger-ui`

---

## 4. DEPLOYMENT FRONTEND KE VERCEL (SESUAI PRD)

Frontend SIPAS telah dilengkapi konfigurasi `vercel.json` dan siap di-*deploy* langsung ke platform Vercel.

### 4.1 Langkah Deployment Menggunakan Vercel CLI
1. Pastikan Vercel CLI terpasang:
   ```bash
   npm install -g vercel
   ```
2. Masuk ke folder frontend dan jalankan *deploy*:
   ```bash
   cd frontend
   vercel --prod
   ```
3. Ikuti petunjuk interaktif pada terminal. Vercel akan menghasilkan URL produksi aktif (contoh: `https://sipas-bandar-lampung.vercel.app`).

### 4.2 Langkah Deployment Melalui GitHub / GitLab
1. Unggah kode ke repositori GitHub.
2. Buka dashboard [Vercel](https://vercel.com) dan pilih **Add New Project**.
3. Hubungkan repositori GitHub Anda.
4. Pada bagian **Root Directory**, pilih folder `frontend`.
5. Klik tombol **Deploy**. Vercel akan membangun *live preview* dan domain produksi otomatis.

---

## 5. BUILD & RUN MOBILE APP FLUTTER

### 5.1 Menjalankan Aplikasi Mobile
1. Masuk ke direktori `mobile_flutter`:
   ```bash
   cd mobile_flutter
   ```
2. Unduh dependensi:
   ```bash
   flutter pub get
   ```
3. Jalankan pada emulator atau perangkat fisik Android/iOS:
   ```bash
   flutter run
   ```

### 5.2 Build File APK / App Bundle untuk Rilis
- **Build Android APK**:
  ```bash
  flutter build apk --release
  ```
  File biner APK akan dihasilkan pada: `build/app/outputs/flutter-apk/app-release.apk`.

---

## 6. FOOTER IDENTITAS RESMI

Sesuai ketentuan PRD dan Sistem Desain SIPAS:
> **Copyright©2026 by Nama Novi Rahmadanti dan Dr. Erliyan Redy Susanto, M.Kom**  
> *Teknologi: Rust Axum High-Performance Backend • PostgreSQL + PostGIS Spatial Engine • Smart City Initiative*

