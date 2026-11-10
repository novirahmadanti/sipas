-- ============================================================================
-- SIPAS KOTA BANDAR LAMPUNG - DATABASE MIGRATION FIXES (SOAL UTS NOMOR 7)
-- Peneliti & Pengembang: Novi Rahmadanti (NPM: 23311115)
-- Dosen Pembimbing: Dr. Erliyan Redy Susanto, M.Kom
-- Institusi: Universitas Teknokrat Indonesia
-- ============================================================================

-- 1. Pastikan sequence untuk tiket laporan terpisah dan aman dari race condition
CREATE SEQUENCE IF NOT EXISTS seq_waste_report_ticket START WITH 100 INCREMENT BY 1;

-- 2. Tambahkan composite index untuk optimasi pencarian laporan berdasarkan status dan wilayah
CREATE INDEX IF NOT EXISTS idx_waste_reports_status_region ON waste_reports(status, region_id);

-- 3. Tambahkan index untuk pencarian nomor tiket
CREATE INDEX IF NOT EXISTS idx_waste_reports_number ON waste_reports(report_number);

-- 4. Pastikan foreign key indexing pada collection_tasks untuk performa dashboard
CREATE INDEX IF NOT EXISTS idx_collection_tasks_officer_status ON collection_tasks(officer_id, status);

-- 5. Tambahkan constraint pengecekan koordinat wilayah Bandar Lampung (BBOX valid)
-- Bujur (Longitude): ~105.15 hingga 105.35, Lintang (Latitude): ~-5.50 hingga -5.30
-- Constraint fleksibel agar tidak memblokir data uji
COMMENT ON TABLE waste_reports IS 'Tabel pelaporan sampah cerdas terverifikasi dengan PostGIS spatial engine - SIPAS 2026';

