# SMART WASTE MANAGEMENT SYSTEM (SIPAS KOTA BANDAR LAMPUNG)
### Berdasarkan Product Requirement Document (PRD) Resmi Tahun 2026

**Penyusun:** Novi Rahmadanti (NPM: 23311115)  
**Dosen Pembimbing:** Dr. Erliyan Redy Susanto, M.Kom  
**Institusi:** Universitas Teknokrat Indonesia (Sang Juara)  
**Mitra Implementasi:** Pemerintah Kota Bandar Lampung (Dinas Lingkungan Hidup)  

---

## 🏛️ 1. IDENTITAS VISUAL RESMI & FOOTER WAJIB

Aplikasi menampilkan dua logo resmi pada area identitas dan header:
1. **Logo Pemerintah Kota Bandar Lampung** (`assets/logo-pemkot.png`)
2. **Logo Universitas Teknokrat Indonesia** (`assets/logo-teknokrat.png`)

### Teks Hak Cipta Wajib (PRD & Civic Design System)
```
Copyright©2026 by Nama Novi Rahmadanti dan Dr. Erliyan Redy Susanto, M.Kom
Teknologi: Rust Axum High-Performance Backend • PostgreSQL + PostGIS Spatial Engine • Smart City Initiative
```

---

## 🚀 2. ARSITEKTUR TEKNOLOGI

- **Backend REST API**: Rust 1.78+, Axum 0.7, Tokio Async Runtime, SQLx Connection Pool
- **Keamanan & Autentikasi**: JWT (JsonWebToken) & Argon2id Password Hashing
- **Database & Spatial Engine**: PostgreSQL 15 + PostGIS Spatial Extension (SRID 4326 WGS84)
- **Frontend Web**: Modern Responsive Web SPA (HTML5, Tailwind CSS v3, Plus Jakarta Sans, Inter, Material Symbols Outlined, Leaflet.js PostGIS Maps)
- **Deployment Frontend**: Vercel Ready (`frontend/vercel.json`)
- **Mobile Application**: Flutter 3.x Multiplatform (Android & iOS)
- **Container Orchestration**: Docker & Docker Compose

---

## 📂 3. STRUKTUR DIREKTORI REPOSITORI

| Direktori / Berkas | Deskripsi |
|---|---|
| `backend/` | Source code backend REST API Rust Axum modular (`main.rs`, `models/`, `handlers/`, `middleware/`, `openapi.rs`, `Cargo.toml`) |
| `frontend/` | Web admin & dashboard responsif civic design hijau emerald (`index.html`, `vercel.json`, `assets/`) |
| `mobile_flutter/` | Source code aplikasi mobile Flutter Clean Architecture (`lib/`, `pubspec.yaml`, `assets/`) |
| `database/` | Skrip skema database PostGIS (`01_schema.sql`) dan data awal seed Kota Bandar Lampung (`02_seed.sql`) |
| `docs/` | Dokumentasi Arsitektur Lengkap, Skema Database ERD, Spesifikasi OpenAPI REST, dan Panduan Deployment |
| `docker-compose.yml` | Konfigurasi kontainer PostgreSQL PostGIS dan Backend Rust |

---

## 👥 4. DUKUNGAN 4 PERAN PENGGUNA (ROLE-BASED ACCESS CONTROL)

1. **Masyarakat (Citizen View)**:
   - Pengaduan sampah dengan foto bukti dan titik koordinat GPS akurat
   - Pilihan kategori sampah: Organik, Anorganik/Plastik, B3/Medis, Puing Renovasi
   - Pelacakan status aduan dengan **Stepper 5 Tahap Visual** (Menunggu Verifikasi → Diterima DLH → Ditugaskan → Dalam Penanganan → Selesai Tuntas)
   - Informasi jadwal ritase truk sampah per kecamatan dan direktori Bank Sampah / daur ulang.

2. **Petugas Kebersihan Lapangan (Field Officer View)**:
   - Tampilan mobile-optimized (`max-w-[480px]`)
   - Penerimaan penugasan laporan spesifik (FR-05)
   - Rute navigasi GPS ke lokasi aduan
   - Pembaruan status pekerjaan (*Dalam Proses* dan *Selesai*)
   - Unggah foto bukti lapangan Sebelum & Sesudah (*Before & After*, FR-06) dan catatan volume terangkut.

3. **Admin DLH Pemda (Dispatch & Verification)**:
   - Dashboard operasional kota
   - Verifikasi aduan: Terima & Tugaskan Petugas (FR-08) atau Tolak dengan alasan wajib (FR-07)
   - Peta sebaran spasial PostGIS interaktif (Leaflet OSM) dengan penanda warna semantik
   - Manajemen jadwal armada kebersihan per kecamatan
   - Ekspor rekapitulasi data laporan ke CSV/Excel.

4. **Pimpinan Daerah / Kepala DLH (Executive KPI Dashboard)**:
   - Lencana khusus: **"Mode Baca Murni / Read-Only" (FR-14)**
   - Metrik KPI utama: 1,428 Laporan, 94.8% Tingkat Penyelesaian, Median Verifikasi 24 Menit, 342.8 Ton Volume Sampah
   - Visualisasi Donut Chart SVG komposisi jenis limbah (Organik 42%, Plastik 35%, Puing 15%, B3 8%)
   - Analitik ketuntasan penanganan per kecamatan prioritas di Kota Bandar Lampung
   - Unduh dokumen laporan evaluasi bulanan.

---

## ⚡ 5. CARA MENJALANKAN SISTEM

### Menjalankan Database & Backend (Docker):
```bash
docker-compose up -d
```
Backend berjalan pada: `http://localhost:8080`  
Dokumentasi Swagger OpenAPI: `http://localhost:8080/swagger-ui`

### Membuka Frontend Web Responsif:
Buka berkas `frontend/index.html` langsung di peramban web modern Anda atau deploy ke Vercel dengan perintah:
```bash
cd frontend && vercel --prod
```

### Menjalankan Mobile App Flutter:
```bash
cd mobile_flutter
flutter pub get
flutter run
```

---

## 📄 6. TAUTAN DAN HAK CIPTA

- **Portal Resmi Pemkot Bandar Lampung**: [https://bandarlampungkota.go.id](https://bandarlampungkota.go.id)
- **Universitas Teknokrat Indonesia**: [https://teknokrat.ac.id](https://teknokrat.ac.id)

*Copyright©2026 by Nama Novi Rahmadanti dan Dr. Erliyan Redy Susanto, M.Kom*

