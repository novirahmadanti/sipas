-- ============================================================================
-- SEED DATA: SIPAS KOTA BANDAR LAMPUNG
-- Sesuai PRD 2026: Novi Rahmadanti & Dr. Erliyan Redy Susanto, M.Kom
-- ============================================================================

-- 1. SEED ROLES
INSERT INTO roles (id, name) VALUES 
(1, 'Masyarakat'),
(2, 'Petugas'),
(3, 'Admin'),
(4, 'Pimpinan')
ON CONFLICT (id) DO UPDATE SET name = EXCLUDED.name;

-- 2. SEED REGIONS (Kecamatan di Kota Bandar Lampung)
INSERT INTO regions (id, name, description) VALUES
(1, 'Way Halim', 'Kecamatan Way Halim, Kota Bandar Lampung (Area Komersial & Permukiman)'),
(2, 'Kedaton', 'Kecamatan Kedaton, Kota Bandar Lampung (Area Pendidikan & Kampus)'),
(3, 'Sukarame', 'Kecamatan Sukarame, Kota Bandar Lampung (Area Kampus UIN & ITERA corridor)'),
(4, 'Tanjung Karang Pusat', 'Kecamatan Tanjung Karang Pusat (Pusat Bisnis & Pasar Bambu Kuning)'),
(5, 'Teluk Betung Selatan', 'Kecamatan Teluk Betung Selatan (Kawasan Pesisir & Kuliner Teluk)'),
(6, 'Kemiling', 'Kecamatan Kemiling (Area Perbukitan & Wisata Alam)'),
(7, 'Rajabasa', 'Kecamatan Rajabasa (Terminal Induk Rajabasa & Permukiman Padat)'),
(8, 'Enggal', 'Kecamatan Enggal (Pusat Kota, Stadion Pahoman, Kantor Pemerintahan)')
ON CONFLICT (id) DO NOTHING;

-- 3. SEED WASTE CATEGORIES
INSERT INTO waste_categories (id, name, code, description, is_recyclable) VALUES
(1, 'Sampah Organik', 'ORG', 'Sisa makanan, daun, sayuran, dan limbah mudah terurai (dapat dikomposkan)', TRUE),
(2, 'Sampah Anorganik / Daur Ulang', 'ANORG', 'Botol plastik PET, kaleng, kardus, karton, dan kertas perkantoran', TRUE),
(3, 'Sampah B3 / Medis Rumah Tangga', 'B3', 'Baterai bekas, lampu neon, jarum suntik rumah tangga, wadah deterjen kimia', FALSE),
(4, 'Limbah Puing & Perabotan Rusak', 'PUING', 'Puing bekas renovasi bangunan, potongan kayu, kasur rusak, perabotan besar', FALSE)
ON CONFLICT (id) DO NOTHING;

-- 4. SEED USERS (Password default: 'Password123!')
-- Hash Argon2id kompatibel untuk sistem
INSERT INTO users (id, role_id, region_id, name, email, password_hash, phone, is_active) VALUES
-- Admin Pemda (Dinas Lingkungan Hidup Bandar Lampung)
(1, 3, 8, 'Hendra Wijaya, S.T. (Admin DLH)', 'admin@bandarlampungkota.go.id', '$argon2id$v=19$m=19456,t=2,p=1$ZGVtb3NhbHQxMjM0NTY3OA$9lJbW4892YqJtC7iR4f3m0+KqXyA9f6Z3tTz2d4mE8U', '081272001122', TRUE),
-- Pimpinan Pemda (Kepala DLH / Walikota Bandar Lampung)
(2, 4, 8, 'Dr. Ir. H. Ahmad Fauzi, M.Si (Kepala Dinas)', 'pimpinan@bandarlampungkota.go.id', '$argon2id$v=19$m=19456,t=2,p=1$ZGVtb3NhbHQxMjM0NTY3OA$9lJbW4892YqJtC7iR4f3m0+KqXyA9f6Z3tTz2d4mE8U', '081179009988', TRUE),
-- Petugas Kebersihan Lapangan 1 (Budi)
(3, 2, 1, 'Budi Santoso (Petugas Truk 04)', 'budi.petugas@bandarlampungkota.go.id', '$argon2id$v=19$m=19456,t=2,p=1$ZGVtb3NhbHQxMjM0NTY3OA$9lJbW4892YqJtC7iR4f3m0+KqXyA9f6Z3tTz2d4mE8U', '085269112233', TRUE),
-- Petugas Kebersihan Lapangan 2 (Rahmat)
(4, 2, 2, 'Rahmat Hidayat (Petugas Tossa 02)', 'rahmat.petugas@bandarlampungkota.go.id', '$argon2id$v=19$m=19456,t=2,p=1$ZGVtb3NhbHQxMjM0NTY3OA$9lJbW4892YqJtC7iR4f3m0+KqXyA9f6Z3tTz2d4mE8U', '085388223344', TRUE),
-- Masyarakat 1 (Andi)
(5, 1, 1, 'Andi Pratama', 'andi.masyarakat@gmail.com', '$argon2id$v=19$m=19456,t=2,p=1$ZGVtb3NhbHQxMjM0NTY3OA$9lJbW4892YqJtC7iR4f3m0+KqXyA9f6Z3tTz2d4mE8U', '081377889900', TRUE),
-- Masyarakat 2 (Siti)
(6, 1, 2, 'Siti Nurhaliza', 'siti.nurhaliza@gmail.com', '$argon2id$v=19$m=19456,t=2,p=1$ZGVtb3NhbHQxMjM0NTY3OA$9lJbW4892YqJtC7iR4f3m0+KqXyA9f6Z3tTz2d4mE8U', '081273445566', TRUE)
ON CONFLICT (id) DO NOTHING;

-- 5. SEED JADWAL PENGANGKUTAN (Waste Schedules)
INSERT INTO waste_schedules (id, region_id, pickup_date, shift_time, route_description, fleet_type, created_by) VALUES
(1, 1, CURRENT_DATE, 'Pagi (06:00 - 09:30 WIB)', 'Jl. Sultan Agung -> Jl. Ki Maja -> Pasar Way Halim', 'Dump Truck 04', 1),
(2, 2, CURRENT_DATE, 'Pagi (06:30 - 10:00 WIB)', 'Jl. ZA Pagar Alam -> Kampus UTI -> Kedaton TPS', 'Armroll Truck 02', 1),
(3, 3, CURRENT_DATE + INTERVAL '1 day', 'Siang (13:00 - 16:30 WIB)', 'Jl. Ryacudu -> Korpri Raya -> Sukarame Baru', 'Dump Truck 06', 1),
(4, 4, CURRENT_DATE + INTERVAL '1 day', 'Malam (20:00 - 23:30 WIB)', 'Kawasan Pertokoan Kartini & Bambu Kuning', 'Armroll Truck 01', 1)
ON CONFLICT (id) DO NOTHING;

-- 6. SEED WASTE REPORTS DENGAN GEOLOCATION POSTGIS (ST_SetSRID(ST_MakePoint(lng, lat), 4326))
INSERT INTO waste_reports (id, report_number, reporter_id, region_id, category_id, description, location, address_text, status, rejection_reason, estimated_volume, created_at, updated_at) VALUES
(1, 'SWM-2026-0001', 5, 1, 1, 'Tumpukan sampah organik sayur dan sisa pasar meluber ke badan jalan dekat halte bus Way Halim.', ST_SetSRID(ST_MakePoint(105.2758, -5.3882), 4326)::geography, 'Jl. Ki Maja No. 45, Perumnas Way Halim, Bandar Lampung', 'Selesai', NULL, '2.5 m³', CURRENT_TIMESTAMP - INTERVAL '2 days', CURRENT_TIMESTAMP - INTERVAL '1 day'),

(2, 'SWM-2026-0002', 5, 2, 2, 'Limbah plastik botol kemasan dan kardus menumpuk di dekat saluran air jalan ZA Pagar Alam samping kampus.', ST_SetSRID(ST_MakePoint(105.2587, -5.3789), 4326)::geography, 'Jl. ZA Pagar Alam No. 9-11, Kedaton, Bandar Lampung (Dekat UTI)', 'Dalam Proses', NULL, '1.8 m³', CURRENT_TIMESTAMP - INTERVAL '1 day', CURRENT_TIMESTAMP - INTERVAL '4 hours'),

(3, 'SWM-2026-0003', 6, 3, 4, 'Puing bekas runtuhan genteng dan kayu sisa renovasi ruko ditinggalkan di trotoar pejalan kaki.', ST_SetSRID(ST_MakePoint(105.2921, -5.3855), 4326)::geography, 'Jl. Endro Suratmin No. 12, Sukarame, Bandar Lampung', 'Ditugaskan', NULL, '3.2 m³', CURRENT_TIMESTAMP - INTERVAL '18 hours', CURRENT_TIMESTAMP - INTERVAL '2 hours'),

(4, 'SWM-2026-0004', 5, 4, 3, 'Ditemukan pembuangan limbah baterai aki bekas dan botol tiner kimia di sudut gang permukiman.', ST_SetSRID(ST_MakePoint(105.2541, -5.4095), 4326)::geography, 'Jl. Raden Intan Gg. Pelita No. 8, Tanjung Karang Pusat', 'Diterima', NULL, '0.5 m³', CURRENT_TIMESTAMP - INTERVAL '5 hours', CURRENT_TIMESTAMP - INTERVAL '1 hour'),

(5, 'SWM-2026-0005', 6, 1, 1, 'Sampah dedaunan dan ranting pohon tumbang setelah hujan deras belum terangkut di taman lingkungan.', ST_SetSRID(ST_MakePoint(105.2710, -5.3920), 4326)::geography, 'Jl. Sultan Agung Blok D, Way Halim', 'Menunggu Verifikasi', NULL, '1.2 m³', CURRENT_TIMESTAMP - INTERVAL '1 hour', CURRENT_TIMESTAMP - INTERVAL '1 hour'),

(6, 'SWM-2026-0006', 5, 5, 2, 'Foto tidak jelas dan berada di dalam pekarangan rumah pribadi yang terkunci rapat.', ST_SetSRID(ST_MakePoint(105.2655, -5.4380), 4326)::geography, 'Jl. Yos Sudarso No. 18, Teluk Betung Selatan', 'Ditolak', 'Lokasi berada di area privat terkunci dan bukan fasilitas umum/lingkungan publik.', '0.4 m³', CURRENT_TIMESTAMP - INTERVAL '3 days', CURRENT_TIMESTAMP - INTERVAL '2 days')
ON CONFLICT (id) DO NOTHING;

-- 7. SEED REPORT PHOTOS
INSERT INTO report_photos (id, report_id, photo_url) VALUES
(1, 1, 'https://images.unsplash.com/photo-1532996122724-e3c354a0b15b?auto=format&fit=crop&w=800&q=80'),
(2, 2, 'https://images.unsplash.com/photo-1611284446314-60a58ac0deb9?auto=format&fit=crop&w=800&q=80'),
(3, 3, 'https://images.unsplash.com/photo-1595278069441-2cf29f8005a4?auto=format&fit=crop&w=800&q=80'),
(4, 4, 'https://images.unsplash.com/photo-1563245372-f21724e3856d?auto=format&fit=crop&w=800&q=80'),
(5, 5, 'https://images.unsplash.com/photo-1503596476-1c12a8ba09a9?auto=format&fit=crop&w=800&q=80')
ON CONFLICT (id) DO NOTHING;

-- 8. SEED STATUS HISTORIES
INSERT INTO report_status_histories (report_id, updated_by, previous_status, new_status, notes, created_at) VALUES
(1, 5, NULL, 'Menunggu Verifikasi', 'Laporan diajukan oleh warga melalui aplikasi mobile.', CURRENT_TIMESTAMP - INTERVAL '2 days'),
(1, 1, 'Menunggu Verifikasi', 'Diterima', 'Laporan diverifikasi valid oleh Admin DLH.', CURRENT_TIMESTAMP - INTERVAL '1 day 20 hours'),
(1, 1, 'Diterima', 'Ditugaskan', 'Ditugaskan ke Petugas Truk 04 Budi Santoso.', CURRENT_TIMESTAMP - INTERVAL '1 day 18 hours'),
(1, 3, 'Ditugaskan', 'Dalam Proses', 'Armada telah tiba di lokasi Way Halim dan mulai pembersihan.', CURRENT_TIMESTAMP - INTERVAL '1 day 4 hours'),
(1, 3, 'Dalam Proses', 'Selesai', 'Area bersih tuntas, sampah seberat 1.4 ton telah diangkut ke TPA Bakung.', CURRENT_TIMESTAMP - INTERVAL '1 day'),

(2, 5, NULL, 'Menunggu Verifikasi', 'Laporan dikirim warga.', CURRENT_TIMESTAMP - INTERVAL '1 day'),
(2, 1, 'Menunggu Verifikasi', 'Diterima', 'Lokasi valid berada dekat fasilitas umum.', CURRENT_TIMESTAMP - INTERVAL '20 hours'),
(2, 1, 'Diterima', 'Ditugaskan', 'Ditugaskan kepada Petugas Rahmat Hidayat (Tossa 02).', CURRENT_TIMESTAMP - INTERVAL '16 hours'),
(2, 4, 'Ditugaskan', 'Dalam Proses', 'Petugas sedang menyortir dan mengangkut botol plastik.', CURRENT_TIMESTAMP - INTERVAL '4 hours'),

(6, 1, 'Menunggu Verifikasi', 'Ditolak', 'Alasan penolakan: Lokasi berada di area privat terkunci dan bukan fasilitas umum/lingkungan publik.', CURRENT_TIMESTAMP - INTERVAL '2 days')
ON CONFLICT DO NOTHING;

-- 9. SEED COLLECTION TASKS
INSERT INTO collection_tasks (id, schedule_id, report_id, officer_id, assigned_by, status, notes, assigned_at, completed_at) VALUES
(1, 1, 1, 3, 1, 'Selesai', 'Prioritas penanganan cepat karena tumpukan pasar mengganggu jalan umum.', CURRENT_TIMESTAMP - INTERVAL '1 day 18 hours', CURRENT_TIMESTAMP - INTERVAL '1 day'),
(2, 2, 2, 4, 1, 'Dalam Proses', 'Bawa karung sortir tambahan untuk pengumpulan sampah plastik daur ulang.', CURRENT_TIMESTAMP - INTERVAL '16 hours', NULL),
(3, 3, 3, 3, 1, 'Ditugaskan', 'Gunakan dump truck kapasitas besar untuk mengangkut bongkaran puing bangunan.', CURRENT_TIMESTAMP - INTERVAL '2 hours', NULL)
ON CONFLICT (id) DO NOTHING;

-- 10. SEED TASK EVIDENCES
INSERT INTO task_evidences (id, task_id, photo_before, photo_after, volume_collected, notes, uploaded_at) VALUES
(1, 1, 'https://images.unsplash.com/photo-1532996122724-e3c354a0b15b?auto=format&fit=crop&w=800&q=80', 'https://images.unsplash.com/photo-1518770660439-4636190af475?auto=format&fit=crop&w=800&q=80', '2.5 m³ (1.4 Ton)', 'Pembersihan tuntas dengan penyiraman air dari tangki damkar mini.', CURRENT_TIMESTAMP - INTERVAL '1 day')
ON CONFLICT (id) DO NOTHING;

-- 11. SEED NOTIFICATIONS
INSERT INTO notifications (user_id, title, message, event_type, reference_id, is_read, created_at) VALUES
(5, 'Laporan Selesai Ditangani', 'Laporan #SWM-2026-0001 di Way Halim telah selesai ditangani oleh Petugas Kebersihan Budi Santoso.', 'REPORT_RESOLVED', 1, FALSE, CURRENT_TIMESTAMP - INTERVAL '1 day'),
(5, 'Laporan Sedang Ditangani', 'Laporan #SWM-2026-0002 di Kedaton saat ini berstatus: Dalam Proses oleh Petugas Rahmat Hidayat.', 'REPORT_IN_PROGRESS', 2, FALSE, CURRENT_TIMESTAMP - INTERVAL '4 hours'),
(3, 'Penugasan Baru Diterima', 'Anda menerima tugas baru #SWM-2026-0003 di Sukarame untuk pembersihan puing bangunan.', 'NEW_TASK', 3, FALSE, CURRENT_TIMESTAMP - INTERVAL '2 hours'),
(1, 'Laporan Baru Masuk', 'Warga Siti Nurhaliza mengirimkan laporan baru #SWM-2026-0005 di Way Halim menunggu verifikasi.', 'NEW_REPORT', 5, TRUE, CURRENT_TIMESTAMP - INTERVAL '1 hour')
ON CONFLICT DO NOTHING;

-- 12. SEED WASTE BANKS (Bank Sampah Kota Bandar Lampung)
INSERT INTO waste_banks (id, name, address, region_id, location, contact, operating_hours, description, is_active) VALUES
(1, 'Bank Sampah Sahabat Alam Way Halim', 'Jl. Sultan Agung No. 28, Way Halim Permai', 1, ST_SetSRID(ST_MakePoint(105.2730, -5.3905), 4326)::geography, '0812-7311-2233', 'Senin - Sabtu (08.00 - 15.00 WIB)', 'Melayani tabungan sampah anorganik warga Way Halim dengan program penukaran sembako.', TRUE),
(2, 'Bank Sampah Hijau Lestari Kedaton', 'Jl. Teuku Umar No. 104, Kedaton', 2, ST_SetSRID(ST_MakePoint(105.2595, -5.3815), 4326)::geography, '0813-9944-5566', 'Selasa - Minggu (08.30 - 16.00 WIB)', 'Pusat edukasi daur ulang limbah plastik mahasiswa dan warga binaan DLH Kota.', TRUE),
(3, 'Bank Sampah Berkah Sukarame', 'Jl. Pulau Sebesi No. 50, Sukarame', 3, ST_SetSRID(ST_MakePoint(105.2890, -5.3890), 4326)::geography, '0852-6633-8899', 'Senin - Jumat (09.00 - 15.00 WIB)', 'Menerima minyak jelantah, karton tebal, dan plastik bersih kemasan.', TRUE)
ON CONFLICT (id) DO NOTHING;

-- 13. SEED RECYCLABLE MATERIALS
INSERT INTO recyclable_materials (waste_bank_id, material_name, category, price_per_kg, unit, description, is_accepted) VALUES
(1, 'Botol PET Bening Bersih', 'Plastik', 4500.00, 'Kg', 'Botol air mineral bening tanpa label dan tutup', TRUE),
(1, 'Kardus / Karton Coklat Tebal', 'Kertas/Karton', 2500.00, 'Kg', 'Kardus mie instan atau karton packing kering', TRUE),
(1, 'Kaleng Minuman Aluminium', 'Logam/Besi', 14000.00, 'Kg', 'Kaleng soda/larutan yang sudah dipipihkan', TRUE),
(2, 'Gelas Plastik PP Bening', 'Plastik', 3500.00, 'Kg', 'Gelas kopi kekinian/teh cup bersih', TRUE),
(2, 'Minyak Goreng Bekas (Jelantah)', 'Minyak Jelantah', 6500.00, 'Liter', 'Minyak jelantah saring bersih dalam jerigen', TRUE),
(3, 'Kertas Arsip / HVS Putih Bekas', 'Kertas/Karton', 3000.00, 'Kg', 'Kertas print kantor atau skripsi bekas tanpa staples', TRUE),
(3, 'Besi Scrap / Plat Logam Bekas', 'Logam/Besi', 5000.00, 'Kg', 'Besi behel atau rongsokan pagar', TRUE)
ON CONFLICT DO NOTHING;

-- Perbarui sequence agar auto increment tidak bentrok
SELECT setval('roles_id_seq', (SELECT MAX(id) FROM roles));
SELECT setval('regions_id_seq', (SELECT MAX(id) FROM regions));
SELECT setval('waste_categories_id_seq', (SELECT MAX(id) FROM waste_categories));
SELECT setval('users_id_seq', (SELECT MAX(id) FROM users));
SELECT setval('waste_schedules_id_seq', (SELECT MAX(id) FROM waste_schedules));
SELECT setval('waste_reports_id_seq', (SELECT MAX(id) FROM waste_reports));
SELECT setval('report_photos_id_seq', (SELECT MAX(id) FROM report_photos));
SELECT setval('collection_tasks_id_seq', (SELECT MAX(id) FROM collection_tasks));
SELECT setval('task_evidences_id_seq', (SELECT MAX(id) FROM task_evidences));
SELECT setval('notifications_id_seq', (SELECT MAX(id) FROM notifications));
SELECT setval('waste_banks_id_seq', (SELECT MAX(id) FROM waste_banks));

