PRODUCT REQUIREMENT DOCUMENT

SMART WASTE MANAGEMENT

Sistem Informasi Pengelolaan Sampah Cerdas Berbasis Web dan Mobile

Versi: 1.0

Tahun: 2026

Disusun untuk: Novi Rahmadanti

Jenis Produk: Sistem Informasi Smart City

Backend: Rust (Axum)

Database: PostgreSQL + PostGIS

Frontend: Web Responsif

Mobile: Flutter

AI Agent Pengembangan: Google Antigravity

Deployment Frontend: Vercel

## INFORMASI DOKUMEN

\|Nama Produk\|Smart Waste Management\|

\|---\|---\|

\|Dokumen\|Product Requirement Document\|

\|Versi\|1.0\|

\|Tanggal\|10 November 2026\|

\|Platform\|Web dan Mobile\|

\|Teknologi backend\|Rust dengan Axum\|

\|Database\|PostgreSQL dan PostGIS\|

\|Frontend\|Web responsif\|

\|Mobile\|Flutter\|

\|Tools pengembangan\|Google Antigravity\|

\|Target deployment frontend\|Vercel\|

Tujuan dokumen: menjadi acuan kebutuhan produk, desain UI/UX,
pengembangan, pengujian, audit keamanan, dan deployment.

## 1. PROBLEM STATEMENT

### 1.1 Latar Belakang

Pengelolaan sampah perkotaan dan kabupaten membutuhkan koordinasi yang
konsisten antara masyarakat, petugas kebersihan, dan pemerintah daerah.
Dalam proses yang belum terintegrasi, laporan penumpukan sampah dapat
tersebar di berbagai saluran, jadwal pengangkutan sulit dipantau,
penugasan petugas tidak selalu terdokumentasi secara terpusat, dan
pimpinan kesulitan memperoleh gambaran kinerja berdasarkan data.

### 1.2 Pernyataan Masalah

Masyarakat, petugas kebersihan, dan pemerintah daerah mengalami hambatan
koordinasi karena pelaporan, penjadwalan, penugasan, pemantauan
pekerjaan, dan informasi daur ulang belum dikelola dalam satu platform.
Dampaknya adalah laporan berisiko terlambat ditangani, masyarakat tidak
mengetahui perkembangan laporan, petugas tidak memperoleh informasi
tugas yang konsisten, dan pemerintah tidak memiliki data operasional
terpadu untuk evaluasi.

### 1.3 Pihak yang Dirugikan

Masyarakat kesulitan melaporkan lokasi dan memantau penanganan. Petugas
kebersihan kesulitan menerima rincian tugas dan mendokumentasikan
penyelesaian. Admin pemerintah daerah menghabiskan waktu untuk merekap
dan mengoordinasikan laporan, jadwal, serta petugas. Pimpinan tidak
memperoleh ringkasan kinerja dan persebaran masalah secara cepat.
Pengelolaan material yang dapat didaur ulang juga kurang terlihat oleh
masyarakat.

### 1.4 Solusi Produk

Smart Waste Management adalah sistem digital berbasis web responsif dan
aplikasi mobile yang menghubungkan masyarakat, petugas kebersihan, admin
pemerintah daerah, dan pimpinan. Sistem mendukung pelaporan dengan foto
dan koordinat, informasi jadwal, verifikasi dan penugasan, pembaruan
status, peta persebaran, direktori bank sampah/material daur ulang,
notifikasi, serta dashboard dan rekapitulasi.

## 2. TARGET USER DAN PERSONA

### 2.1 Target User

Masyarakat: membuat laporan, melihat status, jadwal, dan informasi daur
ulang. Petugas kebersihan: melihat tugas, lokasi, memperbarui status,
dan mengunggah bukti. Admin pemerintah daerah: mengelola laporan,
petugas, jadwal, wilayah, informasi daur ulang, dan rekap. Pimpinan:
membaca dashboard statistik dan evaluasi.

### 2.2 Persona 1 --- Masyarakat

Nama fiktif: Andi, 25 tahun. Konteks: warga yang menggunakan smartphone
dan ingin melaporkan tumpukan sampah di lingkungan. Tujuan: mengirim
laporan dengan cepat, menyertakan foto dan lokasi, mengetahui status,
serta melihat jadwal pengangkutan. Hambatan: tidak mengetahui kanal
pelaporan, kesulitan menjelaskan titik lokasi, dan tidak mengetahui
apakah laporan sudah ditangani. Kebutuhan: form sederhana, pilihan
lokasi GPS/peta, nomor laporan, histori status, jadwal berdasarkan
wilayah, dan notifikasi.

### 2.3 Persona 2 --- Petugas Kebersihan

Nama fiktif: Budi, 35 tahun. Konteks: petugas lapangan yang menggunakan
smartphone untuk menerima dan menyelesaikan tugas. Tujuan: melihat tugas
dan lokasi, memperbarui progres, serta mendokumentasikan pekerjaan.
Hambatan: instruksi dapat tersebar, alamat tidak selalu jelas, dan bukti
pekerjaan sulit direkap. Kebutuhan: daftar tugas, detail laporan, peta,
tombol pembaruan status, unggah foto bukti, dan riwayat pekerjaan.

### 2.4 Pengguna Operasional Lainnya

Admin membutuhkan dashboard pengelolaan dan kontrol akses berdasarkan
wilayah. Pimpinan membutuhkan akses baca terhadap statistik, tren, peta,
dan laporan evaluasi. Keduanya merupakan role sistem wajib meskipun
persona rinci yang diminta dalam PRD dibatasi menjadi dua persona utama.

## 3. GOALS DAN NON-GOALS

### 3.1 Goals

1)  Mengintegrasikan pelaporan sampah. 2) Memudahkan masyarakat mengirim
    laporan dengan foto dan lokasi. 3) Menyediakan jadwal pengangkutan
    berdasarkan wilayah. 4) Memudahkan admin memverifikasi laporan dan
    menugaskan petugas. 5) Memungkinkan petugas memperbarui progres dan
    bukti pekerjaan. 6) Menampilkan persebaran laporan pada peta. 7)
    Menyediakan informasi bank sampah dan material daur ulang. 8)
    Menyediakan notifikasi dan histori. 9) Menyediakan dashboard
    statistik dan evaluasi. 10) Mendukung cakupan seluruh wilayah
    kota/kabupaten melalui struktur wilayah yang dapat dikonfigurasi.

### 3.2 Non-Goals

Versi awal tidak mencakup kendali kendaraan otomatis, sensor IoT,
prediksi volume berbasis machine learning, optimasi rute otomatis,
pembayaran retribusi, maupun sistem akuntansi transaksi bank sampah.
Hal-hal tersebut dapat dipertimbangkan pada fase lanjutan dan tidak
boleh diasumsikan sebagai fitur MVP.

### 3.3 Cakupan Wilayah

Sistem harus mendukung hierarki wilayah yang dapat dikonfigurasi sesuai
data resmi pemerintah daerah, minimal kota/kabupaten, kecamatan, dan
kelurahan/desa. Cakupan penerapan ditujukan untuk seluruh wilayah
kota/kabupaten. Laporan masyarakat dapat langsung dikirim tanpa
persetujuan awal admin; verifikasi admin dilakukan setelah laporan
tersimpan.

## 4. USER STORIES

### 4.1 Masyarakat

US-01 Sebagai masyarakat, saya ingin membuat akun supaya dapat
menggunakan layanan. US-02 Sebagai masyarakat, saya ingin login supaya
dapat mengakses laporan saya. US-03 Sebagai masyarakat, saya ingin
mengirim laporan sampah supaya pemerintah mengetahui lokasi yang
membutuhkan penanganan. US-04 Sebagai masyarakat, saya ingin mengunggah
foto supaya laporan memiliki bukti visual. US-05 Sebagai masyarakat,
saya ingin menentukan titik GPS atau peta supaya lokasi mudah ditemukan.
US-06 Sebagai masyarakat, saya ingin melihat status dan riwayat supaya
mengetahui perkembangan laporan. US-07 Sebagai masyarakat, saya ingin
melihat jadwal pengangkutan supaya mengetahui waktu pelayanan. US-08
Sebagai masyarakat, saya ingin menerima notifikasi supaya mengetahui
perubahan status. US-09 Sebagai masyarakat, saya ingin melihat informasi
bank sampah dan material daur ulang supaya mengetahui alternatif
pengelolaan sampah.

### 4.2 Petugas

US-10 Sebagai petugas, saya ingin melihat daftar tugas supaya mengetahui
pekerjaan yang harus dilakukan. US-11 Sebagai petugas, saya ingin
melihat lokasi pada peta supaya dapat menuju titik penanganan. US-12
Sebagai petugas, saya ingin memperbarui status supaya admin mengetahui
progres. US-13 Sebagai petugas, saya ingin mengunggah bukti foto supaya
penyelesaian terdokumentasi. US-14 Sebagai petugas, saya ingin melihat
riwayat tugas supaya dapat meninjau pekerjaan sebelumnya.

### 4.3 Admin

US-15 Sebagai admin, saya ingin melihat laporan masuk supaya dapat
mengelola pengaduan. US-16 Sebagai admin, saya ingin menerima atau
menolak laporan dengan alasan supaya proses verifikasi tercatat. US-17
Sebagai admin, saya ingin menugaskan petugas supaya laporan ditangani.
US-18 Sebagai admin, saya ingin mengelola jadwal supaya informasi
pelayanan selalu diperbarui. US-19 Sebagai admin, saya ingin mengelola
data petugas dan wilayah supaya penugasan sesuai kewenangan. US-20
Sebagai admin, saya ingin melihat peta laporan supaya mengetahui
persebaran masalah. US-21 Sebagai admin, saya ingin melihat statistik
dan mengekspor rekap supaya dapat mengevaluasi operasional. US-22
Sebagai admin, saya ingin mengelola informasi bank sampah supaya
masyarakat memperoleh informasi yang benar.

### 4.4 Pimpinan

US-23 Sebagai pimpinan, saya ingin melihat dashboard statistik supaya
dapat memantau kondisi pengelolaan sampah. US-24 Sebagai pimpinan, saya
ingin melihat kinerja petugas supaya dapat mengevaluasi pelayanan. US-25
Sebagai pimpinan, saya ingin melihat persebaran laporan per wilayah
supaya dapat menentukan area prioritas. US-26 Sebagai pimpinan, saya
ingin mengakses laporan periodik supaya dapat mendukung pengambilan
keputusan.

## 5. DAFTAR FITUR MVP / V2 / NANTI

### 5.1 MVP --- Seluruh Fitur Wajib

Autentikasi dan role; pelaporan dengan foto; lokasi GPS/pin peta; nomor,
status, dan riwayat laporan; jadwal pengangkutan; dashboard petugas;
daftar tugas dan detail lokasi; pembaruan status dan bukti pekerjaan;
verifikasi laporan; penugasan; manajemen petugas dan wilayah; dashboard
admin; peta persebaran; direktori bank sampah dan material daur ulang;
notifikasi perubahan status; dashboard pimpinan; statistik, filter,
rekap, dan ekspor.

### 5.2 V2

Optimasi rute pengangkutan, analisis tren yang lebih mendalam, peta
kepadatan laporan, pengingat jadwal, integrasi sistem eksternal
pemerintah, dan pengembangan operasional bank sampah jika aturan bisnis
sudah ditetapkan.

### 5.3 Nanti

Integrasi sensor IoT, prediksi volume sampah, pelacakan kendaraan
real-time, rekomendasi berbasis machine learning, dan otomasi
perencanaan armada.

### 5.4 Prioritas

Semua fitur yang dinyatakan wajib oleh pemilik produk masuk MVP. V2 dan
Nanti adalah tambahan di luar daftar wajib. Jika salah satu fitur MVP
belum tersedia, produk belum memenuhi Definition of Done.

## 6. FUNCTIONAL REQUIREMENTS MVP

### FR-01 Autentikasi dan Hak Akses

Sistem menyediakan registrasi/login/logout dan otorisasi role
masyarakat, petugas, admin, dan pimpinan. Password di-hash; sesi/token
memiliki masa berlaku; endpoint memeriksa role dan cakupan wilayah.
Kriteria penerimaan: kredensial salah ditolak, password tidak tersimpan
plaintext, dan pengguna tidak dapat mengakses data di luar
kewenangannya.

### FR-02 Pelaporan Sampah

Masyarakat mengisi kategori, deskripsi, foto, dan lokasi GPS atau pin
peta. Pengiriman tidak memerlukan persetujuan awal admin. Setelah
validasi, sistem menyimpan laporan, membuat nomor unik, mencatat waktu
dan pelapor, lalu menampilkan status awal Menunggu Verifikasi. Kriteria:
laporan berhasil tersimpan dan dapat dilihat oleh pelapor serta admin
yang berwenang.

### FR-03 Status dan Riwayat

Pelapor dapat melihat laporan miliknya dan histori status. Status yang
direncanakan: Menunggu Verifikasi, Diterima, Ditolak, Ditugaskan, Dalam
Proses, Selesai. Setiap perubahan menyimpan status lama/baru, pelaku,
waktu, dan catatan. Kriteria: histori tidak dapat diubah oleh pengguna
biasa.

### FR-04 Jadwal Pengangkutan

Admin mengelola jadwal berdasarkan wilayah, tanggal, rentang waktu, dan
keterangan. Masyarakat melihat jadwal sesuai wilayah. Perubahan jadwal
tercatat. Kriteria: jadwal aktif tampil sesuai filter wilayah dan
tanggal.

### FR-05 Dashboard Petugas

Petugas melihat hanya penugasan yang menjadi tanggung jawabnya, termasuk
nomor laporan, kategori, deskripsi, lokasi, waktu penugasan, tenggat
jika digunakan, dan status. Kriteria: akses tugas petugas lain ditolak.

### FR-06 Pembaruan Pekerjaan

Petugas mengubah status melalui transisi yang diizinkan, menambahkan
catatan, dan mengunggah bukti foto. Sistem mencatat waktu dan identitas
petugas. Kriteria: perubahan status dan bukti tersimpan dan terlihat
oleh admin serta pengguna yang berhak.

### FR-07 Verifikasi

Admin meninjau laporan, foto, dan lokasi; kemudian menerima atau menolak
dengan alasan. Laporan yang dikirim tetap tersimpan walaupun ditolak.
Kriteria: penolakan wajib memiliki alasan; seluruh tindakan masuk
audit/history.

### FR-08 Penugasan

Admin memilih laporan yang diterima dan petugas aktif, menambahkan
catatan serta tenggat opsional. Penugasan tampil pada dashboard petugas.
Kriteria: penugasan hanya dapat dibuat oleh admin berwenang dan seluruh
perubahan tercatat.

### FR-09 Manajemen Petugas dan Wilayah

Admin membuat/memperbarui/menonaktifkan akun petugas serta mengelola
struktur wilayah sesuai kewenangan. Data yang sudah memiliki histori
tidak dihapus permanen tanpa kebijakan retensi. Kriteria: akun nonaktif
tidak menerima tugas baru.

### FR-10 Dashboard Admin

Dashboard menampilkan jumlah laporan per status, tren waktu, aktivitas
petugas, dan filter wilayah/periode. Data harus berasal dari database,
bukan angka statis. Kriteria: hasil filter konsisten dengan data
laporan.

### FR-11 Peta Persebaran

Peta menampilkan laporan berkoordinat, kategori, dan status; menyediakan
filter wilayah/status serta tautan ke detail. Laporan tanpa koordinat
tetap dapat dilihat dalam daftar. Kriteria: titik menggunakan koordinat
tersimpan dan detail mengikuti hak akses.

### FR-12 Bank Sampah dan Daur Ulang

Admin mengelola nama, alamat, koordinat, kontak, deskripsi, status
publikasi, serta material yang diterima. Masyarakat dapat melihat
direktori. Kriteria: hanya informasi aktif yang dipublikasikan.
Transaksi setoran/saldo tidak termasuk MVP sampai aturan bisnis
ditetapkan.

### FR-13 Notifikasi

Sistem membuat notifikasi untuk laporan terkirim, diterima/ditolak,
tugas baru, perubahan progres, pekerjaan selesai, dan perubahan jadwal
bila pengingat diaktifkan. Kegagalan notifikasi tidak boleh membatalkan
penyimpanan transaksi utama. Kanal notifikasi harus diputuskan pada Open
Questions.

### FR-14 Dashboard Pimpinan

Pimpinan melihat agregasi laporan, persentase penyelesaian, tren,
persebaran wilayah, dan kinerja petugas. Akses bersifat baca-saja
kecuali kewenangan lain disetujui. Kriteria: data difilter sesuai
periode/wilayah dan tidak dapat diubah melalui role pimpinan.

### FR-15 Rekap dan Ekspor

Admin/pimpinan melihat rekap berdasarkan periode, wilayah, kategori,
status, dan petugas. Ekspor mengikuti filter dan hak akses. Kriteria:
data ekspor konsisten dengan data yang ditampilkan.

## 7. SKETSA DATA MODEL

### 7.1 Entitas dan Field Kunci

users(id UUID PK, name, email UNIQUE, phone, password_hash, role_id FK,
region_id FK, is_active, created_at, updated_at); roles(id PK, role_name
UNIQUE, description); regions(id PK, parent_id FK, region_name,
region_type, region_code); waste_categories(id PK, category_name,
description, is_recyclable); waste_reports(id PK, report_number UNIQUE,
reporter_id FK, category_id FK, description, location_geom
GEOGRAPHY(Point,4326), address, region_id FK, status, rejection_reason,
created_at, updated_at); report_photos(id PK, report_id FK, file_url,
file_type, uploaded_at); assignments(id PK, report_id FK, officer_id FK,
assigned_by FK, assigned_at, due_at, notes); work_updates(id PK,
assignment_id FK, status, notes, evidence_url, updated_by FK,
updated_at); collection_schedules(id PK, region_id FK, officer_id
nullable FK, collection_date, start_time, end_time, description,
is_active); status_histories(id PK, report_id FK, old_status,
new_status, changed_by FK, notes, changed_at); notifications(id PK,
user_id FK, title, message, event_type, is_read, created_at);
waste_banks(id PK, name, address, location_geom, contact, description,
is_active); recyclable_materials(id PK, waste_bank_id FK, material_name,
description, is_accepted); audit_logs(id PK, actor_id FK, action,
entity_type, entity_id, created_at, metadata JSONB).

### 7.2 Relasi dan Aturan Data

Satu role memiliki banyak users. Satu region dapat memiliki banyak
users, reports, dan schedules. Satu masyarakat dapat membuat banyak
reports. Satu report memiliki banyak photos dan status_histories. Report
dapat memiliki assignment; satu petugas dapat menerima banyak
assignment. Assignment memiliki banyak work_updates. Waste bank memiliki
banyak recyclable_materials. Semua foreign key harus menjaga integritas
referensial. Gunakan indeks pada foreign key, report_number, status,
created_at, region_id, dan indeks spasial GiST untuk kolom geografi.

### 7.3 Validasi Database

PostgreSQL menjadi sumber data utama. PostGIS digunakan untuk koordinat
dan kueri spasial. Terapkan NOT NULL, UNIQUE, CHECK untuk nilai
status/tipe yang dibatasi, foreign key, transaksi untuk operasi
multi-tabel, serta migrasi skema berversi. Waktu disimpan secara
konsisten (disarankan timestamptz) dan ditampilkan menurut zona waktu
wilayah/konfigurasi aplikasi. File foto disimpan pada object storage;
database menyimpan metadata dan URL, bukan blob foto besar kecuali
diputuskan lain.

## 8. EDGE CASE DAN FAILURE STATE

### 8.1 Kasus Tepi

GPS ditolak: pengguna dapat memilih titik manual. GPS tidak tersedia:
tampilkan petunjuk dan opsi manual. Foto gagal diunggah: tampilkan error
dan izinkan retry; jangan menyatakan laporan lengkap jika bukti wajib
belum tersimpan. Format/ukuran file tidak sesuai: tolak dengan pesan
jelas. Koneksi putus saat submit: gunakan idempotency key atau mekanisme
pencegah duplikasi saat retry. Laporan berulang: tandai sebagai
kemungkinan duplikat untuk ditinjau, jangan otomatis menghapus tanpa
aturan. Koordinat di luar wilayah: beri peringatan atau tolak sesuai
batas layanan yang disepakati. Petugas dinonaktifkan dengan tugas aktif:
blokir tugas baru dan minta admin melakukan reassignment. Petugas
mengakses tugas orang lain: tolak. Status tidak sesuai alur: tolak
transisi. Data tanpa koordinat: tetap tampil di daftar dan tidak
dipetakan. Jadwal berubah: perbarui tampilan dan buat notifikasi jika
kanal tersedia.

### 8.2 Failure State

Database/API tidak tersedia: tampilkan pesan gangguan dan catat error
internal. Token kedaluwarsa: minta login ulang. Hak akses tidak cukup:
respons 403 tanpa membocorkan data. Data tidak ditemukan: respons 404.
Input tidak valid: respons 400/422 dengan pesan yang aman. Upload gagal:
jangan membuat referensi file yang tidak ada. Peta gagal dimuat:
tampilkan daftar laporan sebagai alternatif. Notifikasi gagal: transaksi
utama tetap berhasil, catat status pengiriman dan retry sesuai
kebijakan. Dashboard tanpa data: tampilkan keadaan kosong, bukan angka
rekaan.

### 8.3 Konsistensi Status

Alur normal yang diusulkan: Menunggu Verifikasi → Diterima atau Ditolak;
Diterima → Ditugaskan; Ditugaskan → Dalam Proses; Dalam Proses →
Selesai. Pengembalian status, pembatalan, atau pembukaan ulang laporan
belum ditentukan dan harus menjadi aturan eksplisit sebelum
implementasi.

## 9. SUCCESS METRICS

### 9.1 Metrik

Jumlah laporan masuk; persentase laporan selesai; median waktu
verifikasi; median waktu penyelesaian; tingkat keberhasilan submit;
jumlah pengguna masyarakat aktif; jumlah tugas yang diterima dan
diselesaikan petugas; kepatuhan jadwal; tingkat keberhasilan notifikasi;
cakupan wilayah yang terdaftar/aktif; jumlah bank sampah dan material
terdaftar; uptime layanan.

### 9.2 Definisi Pengukuran

Tingkat penyelesaian = jumlah laporan selesai ÷ jumlah laporan yang
diterima untuk diproses × 100%. Waktu verifikasi = waktu verifikasi
dikurangi waktu laporan dibuat. Waktu penyelesaian = waktu selesai
dikurangi waktu laporan diterima/ditugaskan sesuai definisi operasional
yang disepakati. Keberhasilan submit = jumlah submit valid yang
tersimpan ÷ total percobaan submit × 100%. Uptime = waktu layanan
tersedia ÷ total waktu pengamatan × 100%.

### 9.3 Target

Target numerik belum ditetapkan karena baseline operasional, volume
pengguna, SLA, dan kapasitas infrastruktur belum tersedia. Target harus
disepakati bersama pemerintah daerah setelah pengukuran baseline dan uji
coba. Jangan memasukkan angka target tanpa dasar data.

## 10. OPEN QUESTIONS

### 10.1 Pertanyaan yang Harus Diputuskan

OQ-01 Pemerintah daerah mana yang menjadi pemilik/tenant awal? OQ-02
Apakah admin dibatasi berdasarkan kota/kabupaten/kecamatan atau ada
admin pusat? OQ-03 Apakah registrasi masyarakat memerlukan verifikasi
email/nomor telepon? OQ-04 Apakah foto dan lokasi wajib untuk semua
kategori laporan? OQ-05 Batas ukuran dan format foto? OQ-06 Apakah satu
laporan dapat ditugaskan ke beberapa petugas? OQ-07 Siapa yang
mengesahkan status Selesai: petugas atau admin setelah pemeriksaan?
OQ-08 Kanal notifikasi: in-app, email, push, SMS, atau WhatsApp? OQ-09
Jadwal berbasis wilayah, rute, armada, atau kombinasi? OQ-10 Bank sampah
hanya direktori atau termasuk setoran, berat, harga, saldo, dan
pembayaran? OQ-11 Penyedia peta yang dipilih dan kebijakan biaya/API
key? OQ-12 Apakah data wilayah dan petugas sudah tersedia untuk migrasi?
OQ-13 Apakah pimpinan hanya baca atau memiliki hak persetujuan? OQ-14
Flutter ditargetkan untuk Android saja atau Android dan iOS? OQ-15
Berapa lama laporan, foto, dan audit log disimpan? OQ-16 Target pengguna
bersamaan, response time, dan uptime? OQ-17 Sistem perlu integrasi
dengan aplikasi pemerintah yang sudah ada? OQ-18 Bagaimana definisi
prioritas/darurat dan SLA penanganannya? OQ-19 Apakah masyarakat dapat
mengirim laporan anonim? OQ-20 Bagaimana mekanisme pembukaan ulang
laporan yang sudah selesai?

### 10.2 Aturan Penanganan Ambiguitas

Pertanyaan di atas tidak boleh diisi dengan asumsi tersembunyi. Product
owner/pemerintah daerah harus memberikan keputusan. Keputusan dicatat
sebagai perubahan PRD, acceptance criteria, dan/atau konfigurasi sistem
sebelum fitur terkait dinyatakan siap produksi.

## VALIDASI TEKNOLOGI: RUST DAN POSTGRESQL

### A. Validasi Backend Rust

Rust sesuai untuk layanan backend yang membutuhkan performa, keamanan
memori, dan concurrency. Rekomendasi implementasi: Axum untuk HTTP
routing, Tokio untuk runtime asynchronous, SQLx untuk akses PostgreSQL,
Serde untuk serialisasi, serta JWT/session middleware untuk autentikasi.
Validasi wajib mencakup input validation, role-based access control,
error handling, structured logging, migrasi database, dan pengujian API.

### B. Validasi PostgreSQL dan PostGIS

PostgreSQL sesuai sebagai relational database untuk akun, laporan,
jadwal, penugasan, histori, dan notifikasi. PostGIS menambahkan tipe
GEOGRAPHY/GEOMETRY, indeks spasial GiST, serta kueri jarak dan cakupan
wilayah. Validasi wajib mencakup foreign key, unique constraint,
transaksi, indeks, backup/restore, migrasi skema, serta uji kueri
spasial.

### C. Pemetaan Kebutuhan ke Teknologi

\|Kebutuhan\|Teknologi\|Validasi\|

\|---\|---\|---\|

\|API dan business logic\|Rust + Axum + Tokio\|Uji endpoint, validasi
input, beban, concurrency\|

\|Persistensi relasional\|PostgreSQL + SQLx\|Uji constraint, transaksi,
migrasi, backup\|

\|Koordinat dan peta\|PostGIS\|Uji simpan titik, indeks GiST, kueri
spasial\|

\|Web responsif\|Frontend web\|Uji browser, responsivitas,
aksesibilitas\|

\|Aplikasi mobile\|Flutter\|Uji Android/iOS sesuai target yang
diputuskan\|

\|Pengembangan berbantuan AI\|Google Antigravity\|Review kode, jalankan
test, jangan menerima perubahan tanpa verifikasi\|

\|Hosting frontend\|Vercel\|Uji build, environment variables, domain,
deployment\|

## ARSITEKTUR LOGIS

Web responsif dan aplikasi Flutter berkomunikasi melalui HTTPS REST API.
Backend Rust (Axum) memvalidasi autentikasi, role, dan aturan bisnis.
SQLx mengakses PostgreSQL. PostGIS menangani lokasi geografis. File
foto/bukti disimpan pada object storage yang dikonfigurasi; database
menyimpan metadata dan URL. Layanan notifikasi dan penyedia peta
diintegrasikan melalui adapter agar dapat diganti sesuai keputusan
product owner.

## KRITERIA SELESAI (DEFINITION OF DONE)

-   Seluruh fitur MVP pada bagian 5 dan 6 telah diimplementasikan.

-   Empat role dan dashboard sesuai hak akses tersedia.

-   Pelaporan foto/lokasi, jadwal, penugasan, status, peta, direktori
    daur ulang, notifikasi, statistik, dan rekap berfungsi.

-   Backend Rust terhubung ke PostgreSQL dan PostGIS.

-   Frontend web responsif dan aplikasi Flutter selesai sesuai platform
    yang diputuskan.

-   Pengujian fungsional, integrasi, keamanan, dan regresi
    terdokumentasi.

-   Bug kritis dan tinggi diperbaiki dan diuji ulang.

-   Tidak ada secret/credential di source code.

-   Frontend berhasil di-deploy ke Vercel; backend dan database tersedia
    pada hosting produksi yang sesuai.

-   Dokumentasi instalasi, konfigurasi, API, skema database, testing,
    dan keamanan tersedia.

-   Logo resmi Pemda dan Universitas Teknokrat Indonesia ditampilkan
    pada area identitas aplikasi.

-   Footer aplikasi menampilkan teks persis: Copyright©2026 by Nama Novi
    Rahmadanti dan Dr. Erliyan Redy Susanto, M.Kom.

## IDENTITAS VISUAL DAN FOOTER APLIKASI

Aplikasi wajib menampilkan kedua logo yang diberikan pada area
identitas/halaman login atau header aplikasi. Gunakan file logo asli
yang diunggah; jangan menggambar ulang, mengubah proporsi, atau
mengganti dengan logo hasil pencarian. Untuk tampilan responsif,
pertahankan rasio aspek dan gunakan ukuran yang proporsional.

Copyright©2026 by Nama Novi Rahmadanti dan Dr. Erliyan Redy Susanto,
M.Kom

Teks di atas harus tampil pada footer aplikasi secara konsisten pada
halaman utama/dashboard. Pastikan teks tetap terbaca pada desktop dan
mobile, tidak tertutup navigasi, dan tidak berubah dari teks yang
ditetapkan.

> **Catatan aset logo:** PRD ini menggunakan logo Universitas Teknokrat
> Indonesia dan logo Pemerintah Kota Bandar Lampung yang diberikan pada
> percakapan. Untuk menampilkan gambar di preview Markdown/Antigravity,
> simpan kedua file logo ke folder proyek (misalnya `assets/`) lalu
> tambahkan referensi gambar relatif sesuai nama file aset tersebut.
