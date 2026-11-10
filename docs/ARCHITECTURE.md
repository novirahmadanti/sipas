# DOKUMENTASI LENGKAP ARSITEKTUR TEKNOLOGI
## SMART WASTE MANAGEMENT SYSTEM (SIPAS KOTA BANDAR LAMPUNG)

**Product Requirement Document (PRD) Tahun 2026**  
**Peneliti & Pengembang:** Novi Rahmadanti (NPM: 23311115)  
**Dosen Pembimbing:** Dr. Erliyan Redy Susanto, M.Kom  
**Institusi:** Universitas Teknokrat Indonesia  
**Mitra Implementasi:** Pemerintah Kota Bandar Lampung (Dinas Lingkungan Hidup)  

---

## 1. RINGKASAN EKSEKUTIF ARSITEKTUR

Smart Waste Management System (SIPAS) dirancang dengan pendekatan arsitektur modern berkinerja tinggi (*high performance*), aman (*type-safe* & *memory-safe*), dan skalabel untuk melayani pengelolaan sampah terpadu tingkat kota/kabupaten.

```mermaid
flowchart TD
    subgraph Klien["Lapisan Klien (Multi-Platform Client)"]
        A1["Web Responsif (Tailwind CSS v3 + ES6+)"]
        A2["Mobile App Flutter (Android & iOS)"]
    end

    subgraph Gateway["API Gateway & Jaringan"]
        B1["Reverse Proxy / SSL TLS 1.3"]
        B2["CORS & Tracing Middleware"]
        B3["JWT Authentication Guard"]
    end

    subgraph Backend["Backend Microservices (Rust + Axum)"]
        C1["Auth & RBAC Handler (Argon2id + JWT)"]
        C2["Waste Report Service (Geotagging + Upload)"]
        C3["Collection Task & Evidence Service"]
        C4["Schedule & Route Service"]
        C5["Executive KPI Analytics Engine"]
        C6["OpenAPI / Swagger Engine (Utoipa)"]
    end

    subgraph Data["Lapisan Data Terpadu (Database & Spatial Engine)"]
        D1[("PostgreSQL 15 Relational DB")]
        D2[("PostGIS Spatial Extension (SRID 4326)")]
        D3["SQLx Connection Pool (Async Tokio)"]
        D4["Object Storage / File System (Foto Aduan & Bukti)"]
    end

    A1 -->|HTTPS / REST API| B1
    A2 -->|HTTPS / REST API| B1
    B1 --> B2 --> B3
    B3 --> C1 & C2 & C3 & C4 & C5 & C6
    C1 & C2 & C3 & C4 & C5 --> D3
    D3 --> D1 & D2
    C2 & C3 --> D4
```

---

## 2. DETAIL TEKNOLOGI SETIAP LAYER

### 2.1 Backend Stack (Rust + Axum)
- **Bahasa Pemrograman**: Rust (Edition 2021)
  - Memberikan jaminan *memory safety* tanpa *garbage collector*, mencegah *race condition*, dan meminimalkan latensi eksekusi *endpoint*.
- **Web Framework**: Axum 0.7
  - Framework REST API modular berbasis Tokio dan Tower. Axum dipilih karena kompatibilitas penuh dengan ekosistem Tokio, penanganan tipe data request yang ketat (*type-safe extractors*), dan integrasi middleware yang fleksibel.
- **Async Runtime**: Tokio
  - Runtime asynchronous berkinerja tinggi untuk mendukung ribuan koneksi konkuren secara bersamaan dengan penggunaan memori yang sangat hemat.
- **Database Driver & Connection Pool**: SQLx 0.7
  - Driver murni asynchronous (*pure async*) dengan dukungan compile-time query validation dan connection pool terkelola (`PgPool`).
- **Serialisasi / Deserialisasi**: Serde & Serde-JSON
  - Standar de-facto serialisasi Rust dengan nol alokasi biaya tambahan (*zero-cost abstractions*).
- **Keamanan & Autentikasi**:
  - **Argon2id**: Algoritma hashing password modern pemenang *Password Hashing Competition*, tahan terhadap serangan GPU/ASIC dan *side-channel*.
  - **JWT (JsonWebToken)**: Token otentikasi tanpa state (*stateless*) dengan enkripsi klaim role, user ID, dan masa berlaku 24 jam.
- **Geospasial / Spasial**: PostGIS
  - Mengelola koordinat latitude/longitude menggunakan tipe `GEOGRAPHY(Point, 4326)` (WGS 84).
- **Dokumentasi API**: OpenAPI 3.0 & Swagger UI (Utoipa)
  - Otomatis membuat antarmuka Swagger interaktif pada rute `/swagger-ui`.

### 2.2 Database Stack (PostgreSQL 15 + PostGIS)
- **PostgreSQL 15**: Relational Database Management System ACID-compliant yang andal untuk integritas data transaksi perizinan, riwayat status, dan pengguna.
- **Ekstensi PostGIS**: Menghadirkan fungsi spasial standar OGC (*Open Geospatial Consortium*) untuk kueri radius, pemetaan titik aduan, dan kalkulasi jarak TPS ke armada pengangkutan.
- **Spatial Index**: Menggunakan indeks **GiST** (*Generalized Search Tree*) pada kolom `location` sehingga kueri spasial geospasial dapat dieksekusi dalam kompleksitas \(O(\log N)\).

### 2.3 Frontend Web (SIPAS Civic Design System)
- **Arsitektur**: Modern Responsive Single Page Application (SPA)
- **Styling**: Tailwind CSS v3 dengan palet warna civic-tech hijau emerald:
  - `primary`: `#006948` (Emerald DLH)
  - `primary-container`: `#00855d`
  - `background`: `#faf8ff`
  - `surface-container-lowest`: `#ffffff`
- **Tipografi**: Plus Jakarta Sans (Headings & Labels) dan Inter (Body copy).
- **Peta Spasial Web**: Leaflet.js dengan OpenStreetMap tiles dan koordinat PostGIS WGS84 Kota Bandar Lampung.
- **Target Hosting**: Vercel (CI/CD via Git Repository).

### 2.4 Mobile App (Flutter Multiplatform)
- **Framework**: Flutter SDK 3.x (Dart 3)
- **Platform**: Android & iOS
- **Arsitektur**: Clean Architecture (Feature-first: Auth, Citizen, Officer, Schedule, WasteBank)
- **Dependensi Utama**:
  - `http` & `dio`: Komunikasi jaringan REST API ke backend Axum.
  - `geolocator`: Mengambil koordinat GPS akurat dari sensor perangkat keras ponsel.
  - `image_picker`: Mengakses kamera dan galeri untuk foto bukti laporan dan bukti pengerjaan petugas (Before & After).
  - `google_fonts`: Konsistensi tipografi Plus Jakarta Sans dan Inter.

---

## 3. ROLE-BASED ACCESS CONTROL (RBAC) MATRIX

Sistem membedakan akses secara ketat berdasarkan 4 peran resmi:

| Fitur / Endpoint | Masyarakat | Petugas | Admin Pemda | Pimpinan |
|---|:---:|:---:|:---:|:---:|
| Registrasi & Login Mandiri | ✅ | ❌ (Dibuat Admin) | ❌ (Dibuat Admin) | ❌ (Dibuat Admin) |
| Kirim Laporan Aduan Sampah + GPS | ✅ | ❌ | ❌ | ❌ |
| Lihat Riwayat Laporan Milik Sendiri | ✅ | ❌ | ❌ | ❌ |
| Lihat Daftar Tugas Pengangkutan Lapangan | ❌ | ✅ (Hanya tugas sendiri) | ✅ (Semua tugas) | ✅ (Read-only) |
| Mulai Penanganan ("Dalam Proses") | ❌ | ✅ | ❌ | ❌ |
| Selesaikan Tugas + Foto Bukti After (FR-06) | ❌ | ✅ | ❌ | ❌ |
| Verifikasi Laporan ("Diterima" / "Ditolak" FR-07) | ❌ | ❌ | ✅ | ❌ |
| Penugasan Petugas & Armada (FR-08) | ❌ | ❌ | ✅ | ❌ |
| Kelola Jadwal Pengangkutan Wilayah (FR-04) | ❌ (Hanya lihat) | ❌ (Hanya lihat) | ✅ (CRUD) | ❌ (Hanya lihat) |
| Dashboard Operasional & Peta PostGIS (FR-10, 11)| ❌ | ❌ | ✅ | ❌ |
| Dashboard Eksekutif KPI (FR-14) | ❌ | ❌ | ❌ | ✅ (Strict Read-Only) |
| Ekspor Rekapitulasi Data (CSV/PDF) (FR-15) | ❌ | ❌ | ✅ | ✅ |

---

## 4. ALUR PROSES BISNIS & STATE TRANSITION

```mermaid
stateDiagram-v2
    [*] --> MenungguVerifikasi: Masyarakat Mengirim Laporan (FR-02)
    
    MenungguVerifikasi --> Ditolak: Admin Menolak dengan Alasan Wajib (FR-07)
    MenungguVerifikasi --> Diterima: Admin Menyetujui Laporan
    
    Diterima --> Ditugaskan: Admin Menugaskan Petugas & Armada (FR-08)
    
    Ditugaskan --> DalamProses: Petugas Tiba di Lokasi & Memulai Pembersihan (FR-06)
    
    DalamProses --> Selesai: Petugas Mengunggah Bukti Foto After & Volume (FR-06)
    
    Selesai --> [*]: Sampah Diangkut ke TPA Bakung
    Ditolak --> [*]: Laporan Dihentikan (Terdokumentasi di Audit)
```

---

## 5. STRATEGI GEOSPASIAL (POSTGIS ENGINE)

### 5.1 Format Penyimpanan Titik Lokasi
Titik koordinat disimpan dalam format standar WGS 84 geografi:
```sql
location GEOGRAPHY(Point, 4326) NOT NULL
```

### 5.2 Kueri Jarak dan Deteksi Laporan Sekitar (Proximity Search)
Untuk mencari laporan sampah dalam radius tertentu (misal 2 kilometer) dari posisi armada kebersihan:
```sql
SELECT 
    id, 
    report_number, 
    description,
    ST_Distance(location, ST_SetSRID(ST_MakePoint($1, $2), 4326)::geography) AS distance_meters
FROM waste_reports
WHERE ST_DWithin(location, ST_SetSRID(ST_MakePoint($1, $2), 4326)::geography, 2000)
ORDER BY distance_meters ASC;
```

---

## 6. FOOTER IDENTITAS RESMI APLIKASI

Sesuai ketentuan PRD dan Sistem Desain SIPAS:
> **Copyright©2026 by Nama Novi Rahmadanti dan Dr. Erliyan Redy Susanto, M.Kom**  
> *Teknologi: Rust Axum High-Performance Backend • PostgreSQL + PostGIS Spatial Engine • Smart City Initiative*

