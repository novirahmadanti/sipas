-- ============================================================================
-- SMART WASTE MANAGEMENT SYSTEM (SIPAS KOTA BANDAR LAMPUNG)
-- Skema Database: PostgreSQL 15+ dengan Ekstensi PostGIS
-- Peneliti & Pengembang: Novi Rahmadanti (NPM: 23311115)
-- Dosen Pembimbing: Dr. Erliyan Redy Susanto, M.Kom
-- Institusi: Universitas Teknokrat Indonesia
-- ============================================================================

-- Aktifkan Ekstensi PostGIS untuk Geospasial
CREATE EXTENSION IF NOT EXISTS postgis;

-- 1. TABEL ROLES
CREATE TABLE IF NOT EXISTS roles (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) UNIQUE NOT NULL
);

-- 2. TABEL REGIONS (Wilayah Administrasi Kota Bandar Lampung)
CREATE TABLE IF NOT EXISTS regions (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 3. TABEL USERS (Masyarakat, Petugas, Admin Pemda, Pimpinan)
CREATE TABLE IF NOT EXISTS users (
    id SERIAL PRIMARY KEY,
    role_id INT NOT NULL REFERENCES roles(id) ON UPDATE CASCADE,
    region_id INT REFERENCES regions(id) ON UPDATE CASCADE ON DELETE SET NULL,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 4. TABEL WASTE CATEGORIES (Kategori Sampah)
CREATE TABLE IF NOT EXISTS waste_categories (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    code VARCHAR(20) UNIQUE NOT NULL,
    description TEXT,
    is_recyclable BOOLEAN DEFAULT FALSE
);

-- 5. TABEL WASTE REPORTS (Laporan Pengaduan Sampah)
CREATE TABLE IF NOT EXISTS waste_reports (
    id SERIAL PRIMARY KEY,
    report_number VARCHAR(50) UNIQUE NOT NULL,
    reporter_id INT NOT NULL REFERENCES users(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    region_id INT REFERENCES regions(id) ON UPDATE CASCADE ON DELETE SET NULL,
    category_id INT REFERENCES waste_categories(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    description TEXT NOT NULL,
    location GEOGRAPHY(Point, 4326) NOT NULL,
    address_text TEXT,
    status VARCHAR(50) DEFAULT 'Menunggu Verifikasi',
    -- Status valid: 'Menunggu Verifikasi', 'Diterima', 'Ditugaskan', 'Dalam Proses', 'Selesai', 'Ditolak'
    rejection_reason TEXT,
    estimated_volume VARCHAR(50),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_report_status CHECK (
        status IN ('Menunggu Verifikasi', 'Diterima', 'Ditugaskan', 'Dalam Proses', 'Selesai', 'Ditolak')
    )
);

-- 6. TABEL REPORT PHOTOS (Foto Bukti Aduan)
CREATE TABLE IF NOT EXISTS report_photos (
    id SERIAL PRIMARY KEY,
    report_id INT NOT NULL REFERENCES waste_reports(id) ON UPDATE CASCADE ON DELETE CASCADE,
    photo_url VARCHAR(255) NOT NULL,
    uploaded_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 7. TABEL REPORT STATUS HISTORIES (Audit Trail Riwayat Status)
CREATE TABLE IF NOT EXISTS report_status_histories (
    id SERIAL PRIMARY KEY,
    report_id INT NOT NULL REFERENCES waste_reports(id) ON UPDATE CASCADE ON DELETE CASCADE,
    updated_by INT NOT NULL REFERENCES users(id) ON UPDATE CASCADE,
    previous_status VARCHAR(50),
    new_status VARCHAR(50) NOT NULL,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 8. TABEL WASTE SCHEDULES (Jadwal Pengangkutan Wilayah)
CREATE TABLE IF NOT EXISTS waste_schedules (
    id SERIAL PRIMARY KEY,
    region_id INT NOT NULL REFERENCES regions(id) ON UPDATE CASCADE,
    pickup_date DATE NOT NULL,
    shift_time VARCHAR(50) NOT NULL, -- Contoh: 'Pagi (06:00 - 09:00 WIB)', 'Siang (13:00 - 16:00 WIB)'
    route_description TEXT,
    fleet_type VARCHAR(50) DEFAULT 'Dump Truck', -- 'Dump Truck', 'Armroll Truck', 'Motor Sampah Tossa'
    created_by INT NOT NULL REFERENCES users(id) ON UPDATE CASCADE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 9. TABEL COLLECTION TASKS (Penugasan Petugas Kebersihan Lapangan)
CREATE TABLE IF NOT EXISTS collection_tasks (
    id SERIAL PRIMARY KEY,
    schedule_id INT REFERENCES waste_schedules(id) ON UPDATE CASCADE ON DELETE SET NULL,
    report_id INT NOT NULL REFERENCES waste_reports(id) ON UPDATE CASCADE ON DELETE CASCADE,
    officer_id INT NOT NULL REFERENCES users(id) ON UPDATE CASCADE,
    assigned_by INT NOT NULL REFERENCES users(id) ON UPDATE CASCADE,
    status VARCHAR(50) DEFAULT 'Ditugaskan',
    -- Status task: 'Ditugaskan', 'Dalam Proses', 'Selesai'
    notes TEXT,
    assigned_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP WITH TIME ZONE,
    CONSTRAINT chk_task_status CHECK (
        status IN ('Ditugaskan', 'Dalam Proses', 'Selesai')
    )
);

-- 10. TABEL TASK EVIDENCES (Bukti Lapangan Sebelum & Sesudah)
CREATE TABLE IF NOT EXISTS task_evidences (
    id SERIAL PRIMARY KEY,
    task_id INT NOT NULL REFERENCES collection_tasks(id) ON UPDATE CASCADE ON DELETE CASCADE,
    photo_before VARCHAR(255),
    photo_after VARCHAR(255) NOT NULL,
    volume_collected VARCHAR(50),
    notes TEXT,
    uploaded_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 11. TABEL NOTIFICATIONS (Notifikasi Sistem In-App)
CREATE TABLE IF NOT EXISTS notifications (
    id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(id) ON UPDATE CASCADE ON DELETE CASCADE,
    title VARCHAR(150) NOT NULL,
    message TEXT NOT NULL,
    event_type VARCHAR(50) DEFAULT 'STATUS_UPDATE',
    reference_id INT,
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 12. TABEL WASTE BANKS (Direktori Bank Sampah Kota)
CREATE TABLE IF NOT EXISTS waste_banks (
    id SERIAL PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    address TEXT NOT NULL,
    region_id INT REFERENCES regions(id) ON UPDATE CASCADE ON DELETE SET NULL,
    location GEOGRAPHY(Point, 4326),
    contact VARCHAR(50),
    operating_hours VARCHAR(100),
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 13. TABEL RECYCLABLE MATERIALS (Katalog Material Daur Ulang & Harga)
CREATE TABLE IF NOT EXISTS recyclable_materials (
    id SERIAL PRIMARY KEY,
    waste_bank_id INT REFERENCES waste_banks(id) ON UPDATE CASCADE ON DELETE CASCADE,
    material_name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL, -- 'Plastik', 'Kertas/Karton', 'Logam/Besi', 'Kaca', 'Minyak Jelantah'
    price_per_kg NUMERIC(10, 2) DEFAULT 0.00,
    unit VARCHAR(20) DEFAULT 'Kg',
    description TEXT,
    is_accepted BOOLEAN DEFAULT TRUE
);

-- 14. TABEL AUDIT LOGS (Keamanan & Kepatuhan Sistem)
CREATE TABLE IF NOT EXISTS audit_logs (
    id SERIAL PRIMARY KEY,
    actor_id INT REFERENCES users(id) ON UPDATE CASCADE ON DELETE SET NULL,
    action VARCHAR(100) NOT NULL,
    entity_type VARCHAR(50) NOT NULL,
    entity_id INT,
    metadata JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================================
-- INDEKS PERFORMA & GEOSPASIAL (GIST)
-- ============================================================================
CREATE INDEX IF NOT EXISTS idx_waste_reports_location ON waste_reports USING GIST(location);
CREATE INDEX IF NOT EXISTS idx_waste_banks_location ON waste_banks USING GIST(location);
CREATE INDEX IF NOT EXISTS idx_waste_reports_status ON waste_reports(status);
CREATE INDEX IF NOT EXISTS idx_waste_reports_reporter ON waste_reports(reporter_id);
CREATE INDEX IF NOT EXISTS idx_waste_reports_region ON waste_reports(region_id);
CREATE INDEX IF NOT EXISTS idx_waste_reports_created ON waste_reports(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_collection_tasks_officer ON collection_tasks(officer_id);
CREATE INDEX IF NOT EXISTS idx_collection_tasks_status ON collection_tasks(status);
CREATE INDEX IF NOT EXISTS idx_notifications_user_unread ON notifications(user_id, is_read);

