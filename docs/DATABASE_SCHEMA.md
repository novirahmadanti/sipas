# RANCANGAN LENGKAP SKEMA DATABASE (POSTGRESQL + POSTGIS)
## SMART WASTE MANAGEMENT SYSTEM (SIPAS KOTA BANDAR LAMPUNG)

**Product Requirement Document (PRD) Versi 1.0 - Tahun 2026**  
**Penyusun:** Novi Rahmadanti (NPM: 23311115)  
**Dosen Pembimbing:** Dr. Erliyan Redy Susanto, M.Kom  
**Institusi:** Universitas Teknokrat Indonesia  

---

## 1. ENTITY-RELATIONSHIP DIAGRAM (ERD)

```mermaid
erDiagram
    ROLES ||--o{ USERS : "has"
    REGIONS ||--o{ USERS : "resides_in"
    REGIONS ||--o{ WASTE_REPORTS : "located_in"
    REGIONS ||--o{ WASTE_SCHEDULES : "covers"
    REGIONS ||--o{ WASTE_BANKS : "contains"
    
    USERS ||--o{ WASTE_REPORTS : "reports"
    USERS ||--o{ REPORT_STATUS_HISTORIES : "updates"
    USERS ||--o{ COLLECTION_TASKS : "assigned_to_officer"
    USERS ||--o{ COLLECTION_TASKS : "assigned_by_admin"
    USERS ||--o{ NOTIFICATIONS : "receives"
    
    WASTE_CATEGORIES ||--o{ WASTE_REPORTS : "categorizes"
    
    WASTE_REPORTS ||--o{ REPORT_PHOTOS : "contains_photos"
    WASTE_REPORTS ||--o{ REPORT_STATUS_HISTORIES : "has_history"
    WASTE_REPORTS ||--o| COLLECTION_TASKS : "handled_by"
    
    WASTE_SCHEDULES ||--o{ COLLECTION_TASKS : "schedules"
    
    COLLECTION_TASKS ||--o{ TASK_EVIDENCES : "documents_completion"
    
    WASTE_BANKS ||--o{ RECYCLABLE_MATERIALS : "accepts_materials"
```

---

## 2. DETAIL STRUKTUR TABEL & TIPE DATA

### 1. `roles` (Peran Pengguna)
| Kolom | Tipe Data | Constraint | Keterangan |
|---|---|---|---|
| `id` | SERIAL | PRIMARY KEY | ID unik peran |
| `name` | VARCHAR(50) | UNIQUE, NOT NULL | 'Masyarakat', 'Petugas', 'Admin', 'Pimpinan' |

### 2. `users` (Data Akun & Profil Pengguna)
| Kolom | Tipe Data | Constraint | Keterangan |
|---|---|---|---|
| `id` | SERIAL | PRIMARY KEY | ID pengguna |
| `role_id` | INT | NOT NULL, REFERENCES roles(id) | Relasi ke tabel peran |
| `region_id` | INT | NULL, REFERENCES regions(id) | Domisili / Wilayah tugas |
| `name` | VARCHAR(100) | NOT NULL | Nama lengkap |
| `email` | VARCHAR(100) | UNIQUE, NOT NULL | Email login |
| `password_hash` | VARCHAR(255) | NOT NULL | Hash Argon2id |
| `phone` | VARCHAR(20) | NULL | Nomor kontak WhatsApp/HP |
| `is_active` | BOOLEAN | DEFAULT TRUE | Status keaktifan akun |
| `created_at` | TIMESTAMPTZ | DEFAULT CURRENT_TIMESTAMP | Waktu registrasi |
| `updated_at` | TIMESTAMPTZ | DEFAULT CURRENT_TIMESTAMP | Waktu perubahan terakhir |

### 3. `regions` (Wilayah Kecamatan Kota Bandar Lampung)
| Kolom | Tipe Data | Constraint | Keterangan |
|---|---|---|---|
| `id` | SERIAL | PRIMARY KEY | ID wilayah |
| `name` | VARCHAR(100) | NOT NULL | Nama Kecamatan (Way Halim, Kedaton, dll) |
| `description` | TEXT | NULL | Keterangan batas/karakteristik wilayah |
| `created_at` | TIMESTAMPTZ | DEFAULT CURRENT_TIMESTAMP | Waktu input |

### 4. `waste_categories` (Kategori Sampah)
| Kolom | Tipe Data | Constraint | Keterangan |
|---|---|---|---|
| `id` | SERIAL | PRIMARY KEY | ID kategori |
| `name` | VARCHAR(100) | NOT NULL | Nama kategori (Organik, Anorganik, dll) |
| `code` | VARCHAR(20) | UNIQUE, NOT NULL | Kode referensi ('ORG', 'ANORG', 'B3') |
| `description` | TEXT | NULL | Deskripsi dan petunjuk penanganan |
| `is_recyclable` | BOOLEAN | DEFAULT FALSE | Status dapat didaur ulang |

### 5. `waste_reports` (Pengaduan Tumpukan Sampah Masyarakat)
| Kolom | Tipe Data | Constraint | Keterangan |
|---|---|---|---|
| `id` | SERIAL | PRIMARY KEY | ID laporan internal |
| `report_number` | VARCHAR(50) | UNIQUE, NOT NULL | Nomor Tiket format `#SWM-2026-xxxx` |
| `reporter_id` | INT | NOT NULL, REFERENCES users(id) | ID Warga pelapor |
| `region_id` | INT | NULL, REFERENCES regions(id) | Wilayah kecamatan |
| `category_id` | INT | REFERENCES waste_categories(id) | Kategori sampah |
| `description` | TEXT | NOT NULL | Deskripsi masalah |
| `location` | GEOGRAPHY(Point, 4326) | NOT NULL | Koordinat PostGIS WGS84 |
| `address_text` | TEXT | NULL | Alamat/patokan fisik |
| `status` | VARCHAR(50) | DEFAULT 'Menunggu Verifikasi' | 'Menunggu Verifikasi', 'Diterima', 'Ditugaskan', 'Dalam Proses', 'Selesai', 'Ditolak' |
| `rejection_reason` | TEXT | NULL | Alasan wajib penolakan (FR-07) |
| `estimated_volume` | VARCHAR(50) | NULL | Estimasi volume (\(m^3\)/Ton) |
| `created_at` | TIMESTAMPTZ | DEFAULT CURRENT_TIMESTAMP | Waktu pengaduan dikirim |
| `updated_at` | TIMESTAMPTZ | DEFAULT CURRENT_TIMESTAMP | Waktu update status |

### 6. `report_photos` (Foto Aduan Lapangan)
| Kolom | Tipe Data | Constraint | Keterangan |
|---|---|---|---|
| `id` | SERIAL | PRIMARY KEY | ID foto |
| `report_id` | INT | NOT NULL, REFERENCES waste_reports(id) ON DELETE CASCADE | Relasi laporan |
| `photo_url` | VARCHAR(255) | NOT NULL | URL gambar bukti aduan |
| `uploaded_at` | TIMESTAMPTZ | DEFAULT CURRENT_TIMESTAMP | Waktu upload |

### 7. `report_status_histories` (Audit Trail Riwayat Status)
| Kolom | Tipe Data | Constraint | Keterangan |
|---|---|---|---|
| `id` | SERIAL | PRIMARY KEY | ID histori |
| `report_id` | INT | NOT NULL, REFERENCES waste_reports(id) ON DELETE CASCADE | ID laporan |
| `updated_by` | INT | NOT NULL, REFERENCES users(id) | Aktor pengubah status |
| `previous_status` | VARCHAR(50) | NULL | Status sebelumnya |
| `new_status` | VARCHAR(50) | NOT NULL | Status baru |
| `notes` | TEXT | NULL | Catatan verifikasi / lapangan |
| `created_at` | TIMESTAMPTZ | DEFAULT CURRENT_TIMESTAMP | Timestamp perubahan |

### 8. `waste_schedules` (Jadwal Ritase Truk Kebersihan)
| Kolom | Tipe Data | Constraint | Keterangan |
|---|---|---|---|
| `id` | SERIAL | PRIMARY KEY | ID jadwal |
| `region_id` | INT | NOT NULL, REFERENCES regions(id) | Wilayah operasional |
| `pickup_date` | DATE | NOT NULL | Tanggal pengangkutan |
| `shift_time` | VARCHAR(50) | NOT NULL | 'Pagi (06:00 - 09:30 WIB)', dll |
| `route_description` | TEXT | NULL | Rincian jalan yang dilalui |
| `fleet_type` | VARCHAR(50) | DEFAULT 'Dump Truck' | Jenis armada (Dump Truck, Tossa) |
| `created_by` | INT | NOT NULL, REFERENCES users(id) | Admin pembuat jadwal |
| `created_at` | TIMESTAMPTZ | DEFAULT CURRENT_TIMESTAMP | Waktu input jadwal |

### 9. `collection_tasks` (Penugasan Petugas Lapangan)
| Kolom | Tipe Data | Constraint | Keterangan |
|---|---|---|---|
| `id` | SERIAL | PRIMARY KEY | ID penugasan |
| `schedule_id` | INT | NULL, REFERENCES waste_schedules(id) | Relasi jadwal ritase |
| `report_id` | INT | NOT NULL, REFERENCES waste_reports(id) | Laporan yang dibersihkan |
| `officer_id` | INT | NOT NULL, REFERENCES users(id) | Petugas yang ditugaskan |
| `assigned_by` | INT | NOT NULL, REFERENCES users(id) | Admin yang memberi tugas |
| `status` | VARCHAR(50) | DEFAULT 'Ditugaskan' | 'Ditugaskan', 'Dalam Proses', 'Selesai' |
| `notes` | TEXT | NULL | Instruksi khusus |
| `assigned_at` | TIMESTAMPTZ | DEFAULT CURRENT_TIMESTAMP | Waktu penugasan |
| `completed_at` | TIMESTAMPTZ | NULL | Waktu penyelesaian tuntas |

### 10. `task_evidences` (Bukti Foto Lapangan Sebelum & Sesudah)
| Kolom | Tipe Data | Constraint | Keterangan |
|---|---|---|---|
| `id` | SERIAL | PRIMARY KEY | ID bukti |
| `task_id` | INT | NOT NULL, REFERENCES collection_tasks(id) ON DELETE CASCADE | ID penugasan |
| `photo_before` | VARCHAR(255) | NULL | Foto kondisi sebelum pengerjaan |
| `photo_after` | VARCHAR(255) | NOT NULL | Foto kondisi bersih tuntas (Wajib) |
| `volume_collected` | VARCHAR(50) | NULL | Volume sampah terangkut |
| `notes` | TEXT | NULL | Catatan lapangan petugas |
| `uploaded_at` | TIMESTAMPTZ | DEFAULT CURRENT_TIMESTAMP | Waktu upload bukti |

### 11. `notifications` (Notifikasi Sistem In-App)
| Kolom | Tipe Data | Constraint | Keterangan |
|---|---|---|---|
| `id` | SERIAL | PRIMARY KEY | ID notifikasi |
| `user_id` | INT | NOT NULL, REFERENCES users(id) ON DELETE CASCADE | Penerima notifikasi |
| `title` | VARCHAR(150) | NOT NULL | Judul notifikasi |
| `message` | TEXT | NOT NULL | Isi pesan notifikasi |
| `event_type` | VARCHAR(50) | DEFAULT 'STATUS_UPDATE' | Tipe event notifikasi |
| `reference_id` | INT | NULL | ID entitas terkait (report_id) |
| `is_read` | BOOLEAN | DEFAULT FALSE | Status keterbacaan |
| `created_at` | TIMESTAMPTZ | DEFAULT CURRENT_TIMESTAMP | Waktu kirim |

---

## 3. INDEKS KINERJA & SPASIAL (GIST)

```sql
-- Indeks Spasial PostGIS Berbasis GiST
CREATE INDEX idx_waste_reports_location ON waste_reports USING GIST(location);
CREATE INDEX idx_waste_banks_location ON waste_banks USING GIST(location);

-- Indeks B-Tree Integritas Relasional & Filter Cepat
CREATE INDEX idx_waste_reports_status ON waste_reports(status);
CREATE INDEX idx_waste_reports_reporter ON waste_reports(reporter_id);
CREATE INDEX idx_waste_reports_region ON waste_reports(region_id);
CREATE INDEX idx_waste_reports_created ON waste_reports(created_at DESC);
CREATE INDEX idx_collection_tasks_officer ON collection_tasks(officer_id);
CREATE INDEX idx_collection_tasks_status ON collection_tasks(status);
CREATE INDEX idx_notifications_user_unread ON notifications(user_id, is_read);
```

---

## 4. FOOTER WAJIB SISTEM

> **Copyright©2026 by Nama Novi Rahmadanti dan Dr. Erliyan Redy Susanto, M.Kom**  
> *Teknologi: Rust Axum High-Performance Backend • PostgreSQL + PostGIS Spatial Engine • Smart City Initiative*

