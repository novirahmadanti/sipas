# DOKUMENTASI REST API & SPESIFIKASI ENDPOINT
## SMART WASTE MANAGEMENT SYSTEM (SIPAS KOTA BANDAR LAMPUNG)

**Backend Framework:** Rust (Axum 0.7) + Tokio Async Runtime  
**Database:** PostgreSQL 15 + PostGIS Spatial Engine  
**Otentikasi:** JWT Bearer Token (24 Jam) + Argon2id Hashing  
**OpenAPI / Swagger UI URL:** `http://localhost:8080/swagger-ui`  
**JSON Schema Spec:** `http://localhost:8080/api-docs/openapi.json`  

---

## 1. DAFTAR ENDPOINT LENGKAP

### 1.1 Autentikasi (`/api/auth`)

#### `POST /api/auth/register`
Mendaftarkan akun baru (default role Masyarakat).
- **Akses**: Publik
- **Request Body**:
```json
{
  "name": "Andi Pratama",
  "email": "andi@gmail.com",
  "password": "Password123!",
  "phone": "081377889900",
  "region_id": 1,
  "role_id": 1
}
```
- **Response 201 Created**:
```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "token_type": "Bearer",
  "expires_in_hours": 24,
  "user": {
    "id": 5,
    "name": "Andi Pratama",
    "email": "andi@gmail.com",
    "phone": "081377889900",
    "role_id": 1,
    "role_name": "Masyarakat",
    "region_id": 1,
    "region_name": "Way Halim",
    "created_at": "2026-11-10T18:00:00Z"
  }
}
```

#### `POST /api/auth/login`
Autentikasi kredensial pengguna.
- **Akses**: Publik
- **Request Body**:
```json
{
  "email": "admin@bandarlampungkota.go.id",
  "password": "Password123!"
}
```
- **Response 200 OK**: Mengembalikan token JWT dan profil peran (`Admin`, `Petugas`, `Masyarakat`, `Pimpinan`).

#### `GET /api/auth/me`
Mendapatkan informasi profil pengguna yang sedang login.
- **Akses**: Memerlukan Bearer Token

---

### 1.2 Pengaduan Sampah (`/api/reports`)

#### `GET /api/reports`
Mendapatkan daftar laporan sampah (Mendukung filter `status`, `region_id`, `search`).
- **Akses**: Publik / Token Terautentikasi (Masyarakat melihat laporannya sendiri, Admin melihat seluruh kota).
- **Response 200 OK**:
```json
[
  {
    "id": 1,
    "report_number": "SWM-2026-0001",
    "reporter_id": 5,
    "reporter_name": "Andi Pratama",
    "reporter_phone": "081377889900",
    "region_id": 1,
    "region_name": "Way Halim",
    "category_id": 1,
    "category_name": "Sampah Organik",
    "description": "Tumpukan sampah pasar meluber ke badan jalan dekat halte bus Way Halim.",
    "latitude": -5.388200,
    "longitude": 105.275800,
    "address_text": "Jl. Ki Maja No. 45, Way Halim",
    "status": "Selesai",
    "rejection_reason": null,
    "estimated_volume": "2.5 m³",
    "photos": [
      {
        "id": 1,
        "report_id": 1,
        "photo_url": "https://images.unsplash.com/photo-1532996122724-e3c354a0b15b",
        "uploaded_at": "2026-11-08T08:30:00Z"
      }
    ],
    "assigned_officer_id": 3,
    "assigned_officer_name": "Budi Santoso (Truk 04)",
    "created_at": "2026-11-08T08:30:00Z",
    "updated_at": "2026-11-09T14:15:00Z"
  }
]
```

#### `POST /api/reports`
Mengajukan pengaduan sampah baru dengan koordinat PostGIS dan unggahan foto (FR-02).
- **Akses**: Masyarakat (Bearer Token)
- **Request Body**:
```json
{
  "category_id": 1,
  "region_id": 1,
  "description": "Sampah dedaunan menumpuk setelah pemangkasan pohon.",
  "latitude": -5.388200,
  "longitude": 105.275800,
  "address_text": "Jl. Ki Maja No. 45, Way Halim",
  "photo_urls": [
    "https://example.com/uploads/foto1.jpg"
  ],
  "estimated_volume": "1.5 m³"
}
```
- **Response 201 Created**: Status awal otomatis `Menunggu Verifikasi`, nomor tiket ter-generate `#SWM-2026-xxxx`.

#### `PUT /api/reports/{id}/verify`
Admin memverifikasi laporan: Menerima atau Menolak (FR-07).
- **Akses**: Admin Pemda
- **Request Body (Menerima & Menugaskan)**:
```json
{
  "action": "terima",
  "assign_to_officer_id": 3,
  "notes": "Prioritaskan sebelum siang hari"
}
```
- **Request Body (Menolak dengan Alasan Wajib)**:
```json
{
  "action": "tolak",
  "rejection_reason": "Lokasi berada di area ruko privat terkunci, bukan fasilitas publik."
}
```

---

### 1.3 Penugasan Petugas Lapangan (`/api/tasks`)

#### `GET /api/tasks`
Mendapatkan daftar tugas petugas lapangan.
- **Akses**: Petugas (hanya melihat tugasnya sendiri FR-05) atau Admin.

#### `POST /api/tasks/assign`
Admin mengalokasikan laporan ke petugas kebersihan tertentu (FR-08).
- **Akses**: Admin Pemda
- **Request Body**:
```json
{
  "report_id": 5,
  "officer_id": 3,
  "schedule_id": 1,
  "notes": "Gunakan armada Dump Truck 04 kapasitas 6 ton"
}
```

#### `PUT /api/tasks/{id}/status`
Petugas memperbarui progres pengerjaan lapangan (FR-06).
- **Akses**: Petugas yang ditugaskan
- **Request Body**:
```json
{
  "status": "Selesai",
  "notes": "Pembersihan tuntas, area telah disemprot desinfektan.",
  "photo_before": "https://example.com/uploads/before.jpg",
  "photo_after": "https://example.com/uploads/after.jpg",
  "volume_collected": "2.2 m³ (1.3 Ton)"
}
```

---

### 1.4 Jadwal Pengangkutan (`/api/schedules`)

#### `GET /api/schedules`
Mendapatkan jadwal ritase armada pengangkutan berdasarkan wilayah kecamatan (FR-04).
- **Akses**: Publik

#### `POST /api/schedules`
Admin menambahkan jadwal pengangkutan ritase baru.
- **Akses**: Admin Pemda

---

### 1.5 Bank Sampah & Daur Ulang (`/api/waste-banks`)

#### `GET /api/waste-banks`
Direktori Bank Sampah aktif Kota Bandar Lampung beserta katalog harga beli material daur ulang (FR-12).
- **Akses**: Publik

---

### 1.6 Dashboard Eksekutif & Statistik (`/api/dashboard/stats`)

#### `GET /api/dashboard/stats`
Mendapatkan metrik analitik real-time dari database PostgreSQL untuk Admin dan Pimpinan KPI (FR-10, FR-14).
- **Response 200 OK**:
```json
{
  "total_reports": 1428,
  "pending_verification": 42,
  "in_progress": 78,
  "completed": 1308,
  "rejected": 35,
  "completion_rate_percentage": 94.8,
  "median_verification_minutes": 24,
  "total_volume_collected_ton": 342.8,
  "category_distribution": [
    { "category_name": "Sampah Organik", "count": 600, "percentage": 42.0 },
    { "category_name": "Sampah Anorganik", "count": 500, "percentage": 35.0 },
    { "category_name": "Puing Konstruksi", "count": 214, "percentage": 15.0 },
    { "category_name": "B3 Medis", "count": 114, "percentage": 8.0 }
  ],
  "region_distribution": [
    { "region_name": "Way Halim", "total": 342, "completed": 328 },
    { "region_name": "Kedaton", "total": 288, "completed": 268 },
    { "region_name": "Sukarame", "total": 254, "completed": 241 }
  ]
}
```

---

## 2. FOOTER WAJIB SISTEM

> **Copyright©2026 by Nama Novi Rahmadanti dan Dr. Erliyan Redy Susanto, M.Kom**  
> *Teknologi: Rust Axum High-Performance Backend • PostgreSQL + PostGIS Spatial Engine • Smart City Initiative*

