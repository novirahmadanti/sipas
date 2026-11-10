---
name: sipas-civic-design
description: Design system SIPAS (Smart Waste Management Kota Bandar Lampung). Gunakan saat membuat atau mengubah halaman UI/dashboard bergaya civic-tech hijau emerald dengan Tailwind, multi-role (Masyarakat, Petugas, Admin, Pimpinan), lengkap dengan token warna, tipografi, komponen, dan footer wajib.
---

# SIPAS Civic Design System

Gaya: civic-tech pemerintah daerah, bersih, informatif, dominan hijau emerald, kartu putih di atas latar lavender muda. Bahasa UI: **Bahasa Indonesia**.

## 1. Stack & Setup Wajib

- HTML tunggal, `<html lang="id">`, viewport responsif.
- Tailwind CSS v3 via CDN: `https://cdn.tailwindcss.com?plugins=forms,container-queries` dengan `darkMode: "class"`.
- Font: **Plus Jakarta Sans** (heading, label, judul) dan **Inter** (body) dari Google Fonts.
- Ikon: **Material Symbols Outlined** (`FILL 0, wght 400, opsz 24`; gunakan FILL 1 untuk ikon aktif/penting).
- CSS tambahan minimal:
```css
.material-symbols-outlined{font-variation-settings:'FILL' 0,'wght' 400,'GRAD' 0,'opsz' 24;display:inline-block;vertical-align:middle;line-height:1}
.custom-scroll::-webkit-scrollbar{width:6px;height:6px}
.custom-scroll::-webkit-scrollbar-thumb{background:#bccac0;border-radius:4px}
```

## 2. Tailwind Config (salin apa adanya)

```js
tailwind.config = { darkMode: "class", theme: { extend: {
  colors: {
    "primary":"#006948","primary-container":"#00855d","on-primary":"#ffffff","on-primary-container":"#f5fff7",
    "primary-fixed":"#85f8c4","primary-fixed-dim":"#68dba9","on-primary-fixed":"#002114","on-primary-fixed-variant":"#005137",
    "secondary":"#2b6954","secondary-container":"#adedd3","on-secondary":"#ffffff","on-secondary-container":"#306d58",
    "secondary-fixed":"#b0f0d6","secondary-fixed-dim":"#95d3ba","on-secondary-fixed":"#002117","on-secondary-fixed-variant":"#0b513d",
    "tertiary":"#006194","tertiary-container":"#007bb9","on-tertiary":"#ffffff","on-tertiary-container":"#fdfcff",
    "tertiary-fixed":"#cce5ff","tertiary-fixed-dim":"#93ccff","on-tertiary-fixed":"#001d31","on-tertiary-fixed-variant":"#004b73",
    "error":"#ba1a1a","on-error":"#ffffff","error-container":"#ffdad6","on-error-container":"#93000a",
    "background":"#faf8ff","on-background":"#131b2e","surface":"#faf8ff","surface-bright":"#faf8ff","surface-dim":"#d2d9f4",
    "surface-tint":"#006c4a","surface-variant":"#dae2fd","on-surface":"#131b2e","on-surface-variant":"#3d4a42",
    "surface-container-lowest":"#ffffff","surface-container-low":"#f2f3ff","surface-container":"#eaedff",
    "surface-container-high":"#e2e7ff","surface-container-highest":"#dae2fd",
    "outline":"#6d7a72","outline-variant":"#bccac0","inverse-surface":"#283044","inverse-on-surface":"#eef0ff","inverse-primary":"#68dba9"
  },
  borderRadius: {DEFAULT:"0.25rem",lg:"0.5rem",xl:"0.75rem",full:"9999px"},
  spacing: {"space-xs":"0.25rem","space-sm":"0.5rem","space-md":"1rem","space-lg":"1.5rem","space-xl":"2rem","gutter":"1.5rem","gutter-mobile":"1rem","margin":"2rem","margin-mobile":"1rem"},
  fontFamily: { /* semua label/headline/title/display: ["Plus Jakarta Sans"]; body-*: ["Inter"] */ },
  fontSize: {
    "display-lg":["48px",{lineHeight:"56px",fontWeight:"700"}],"display-lg-mobile":["32px",{lineHeight:"40px",fontWeight:"700"}],
    "headline-xl":["36px",{lineHeight:"44px",fontWeight:"700"}],"headline-xl-mobile":["26px",{lineHeight:"34px",fontWeight:"700"}],
    "headline-lg":["28px",{lineHeight:"36px",fontWeight:"600"}],"headline-md":["22px",{lineHeight:"30px",fontWeight:"600"}],
    "headline-sm":["18px",{lineHeight:"26px",fontWeight:"600"}],"title-md":["16px",{lineHeight:"24px",fontWeight:"600"}],
    "body-lg":["16px",{lineHeight:"26px",fontWeight:"400"}],"body-md":["14px",{lineHeight:"22px",fontWeight:"400"}],"body-sm":["12px",{lineHeight:"18px",fontWeight:"400"}],
    "label-lg":["14px",{lineHeight:"20px",fontWeight:"600"}],"label-md":["12px",{lineHeight:"16px",fontWeight:"600"}],"label-sm":["11px",{lineHeight:"14px",fontWeight:"700"}]
  }
}}}
```
Pakai nama token (`bg-surface-container-lowest`, `text-on-surface-variant`, `border-outline-variant`), bukan hex mentah, kecuali warna status di bagian 4.

## 3. Prinsip Visual

- Latar halaman `bg-background`; kartu `bg-surface-container-lowest border border-outline-variant rounded-xl shadow-sm`.
- Header sticky `bg-surface-container-lowest border-b border-outline-variant shadow-sm z-50`.
- Aksi utama: `bg-primary text-on-primary hover:bg-primary-container rounded-lg shadow-sm active:scale-95 transition-all`.
- Aksi sekunder: `border border-outline-variant text-on-surface hover:bg-surface-container`.
- Aksi destruktif/tolak: `bg-error text-on-error` atau `bg-error-container text-on-error-container`.
- Header kartu: ikon `text-primary text-[20px–22px]` + judul `text-title-md font-bold`, subjudul `text-body-sm text-on-surface-variant`, dipisah `border-b border-outline-variant pb-3`.
- ID tiket selalu `font-mono font-bold text-primary`, format `#SWM-2026-0000`.
- Grid 12 kolom (`lg:grid-cols-12`), pola umum 7/5 atau 8/4. Lebar konten `max-w-7xl mx-auto p-4 md:p-6 lg:p-8`, jarak antarblok `space-y-6`.
- Mobile petugas: kolom `max-w-[480px]` di tengah, bottom navigation sticky.

## 4. Warna Semantik Status (konsisten di semua halaman)

| Status | Warna | Kelas badge |
|---|---|---|
| Menunggu verifikasi | Kuning/amber | `bg-amber-100 text-amber-900` (+ dot `animate-pulse`) |
| Diterima / Ditugaskan | Biru | `bg-blue-100 text-blue-900` |
| Dalam proses / ditangani | Hijau primer atau amber aktif | `bg-primary-fixed text-on-primary-fixed` |
| Selesai / tuntas | Hijau emerald | `bg-emerald-100 text-emerald-800` |
| Kritis / menumpuk / ditolak | Merah | `bg-error-container text-on-error-container` |
| Bank sampah | Biru tersier | `bg-tertiary-container` |

Kategori sampah: Organik = hijau (`eco`/`compost`), Anorganik = biru (`recycling`), B3/Medis = merah (`warning`), Puing = amber/netral (`construction`).

## 5. Komponen Standar

1. **Header sipas**: dua badge logo (Pemkot Bandar Lampung + Universitas Teknokrat Indonesia, kotak `w-10 h-10 rounded-lg`), judul "SIPAS Kota Bandar Lampung" `text-headline-sm font-bold text-primary`, subjudul, ikon notifikasi (dot merah `ring-2`), bantuan, tombol "Masuk Akun" primer.
2. **Role switcher** (4 peran: Masyarakat, Petugas Lapangan, Admin Pemda, Pimpinan KPI): tab aktif `text-primary font-bold border-b-2 border-primary bg-surface-container-lowest shadow-sm`, tidak aktif `text-on-surface-variant hover:bg-surface-container`. Ganti tampilan dengan toggle class `hidden` pada `#view-<role>`. Sediakan versi mobile (pill scroll horizontal) dan floating demo bar.
3. **Stepper 5 tahap**: Menunggu Verifikasi → Diterima DLH → Ditugaskan → Dalam Penanganan → Selesai. Selesai = lingkaran `bg-primary` + ikon check; aktif = amber/primary dengan `animate-pulse`/`ring-4`; berikutnya `opacity-40`.
4. **Kartu KPI**: label uppercase `text-label-sm tracking-wider text-on-surface-variant`, angka besar `text-headline-lg/xl font-bold`, ikon dalam kotak `w-8 h-8 rounded-lg`, footer tren `border-t` dengan ikon `trending_up`.
5. **Tabel verifikasi**: `thead bg-surface-container-low uppercase text-xs tracking-wider`, `tbody divide-y divide-outline-variant/60`, baris `hover:bg-surface-container-low/50`, aksi "Terima & Tugaskan" (primer) dan "Tolak" (error).
6. **Modal**: `fixed inset-0 bg-inverse-surface/60 backdrop-blur-sm z-50 flex items-center justify-center p-4`, panel `rounded-xl max-w-md/lg border shadow-2xl`, tutup dengan tombol X dan tombol Escape. Modal tolak **wajib** berisi kategori alasan + catatan wajib (PRD FR-07).
7. **Form**: input `h-10 px-3 rounded-lg border border-outline-variant focus:border-primary focus:ring-1 focus:ring-primary`, label `text-label-md font-semibold`, kategori sampah sebagai radio-card (`has-[:checked]:border-primary has-[:checked]:bg-secondary-fixed/20`), dropzone `border-2 border-dashed rounded-xl`.
8. **Peta spasial (mockup)**: kanvas `h-80/96 rounded-lg`, pin bulat `w-8 h-8 border-2 border-white shadow-lg` berwarna sesuai status (merah kritis dengan `animate-ping`), tooltip hover, legenda kiri bawah, kontrol zoom kanan atas, label "PostGIS".
9. **Grafik**: bar CSS (tinggi persentase, `bg-primary` vs `bg-tertiary-container`/`bg-surface-container-high`), progress bar `h-2 rounded-full bg-surface-container` dengan isi berwarna, donut SVG `stroke-dasharray` (organik `#006948`, plastik `#007bb9`, puing `#2b6954`, B3 `#ba1a1a`).
10. **Toast**: kanan atas/bawah, `bg-surface-container-lowest border rounded-xl shadow-xl`, slide dengan `translate-y` + `opacity`, hilang otomatis 3–4 detik.
11. **Aksesibilitas**: `aria-label` pada tombol ikon, kontras teks pada token `on-*`, target sentuh ≥ 36px.

## 6. Footer Wajib (jangan diubah)

Setiap halaman SIPAS harus memuat:
- Judul: **SIPAS Kota Bandar Lampung**
- Teks hak cipta persis: `Copyright©2026 by Nama Novi Rahmadanti dan Dr. Erliyan Redy Susanto, M.Kom`
- Baris teknologi: `Teknologi: Rust Axum High-Performance Backend • PostgreSQL + PostGIS Spatial Engine • Smart City Initiative`
- Tautan: Portal Resmi Pemkot (`https://bandarlampungkota.go.id`), Universitas Teknokrat Indonesia (`https://teknokrat.ac.id`), Kebijakan Privasi, Kontak Pengaduan.
- Gaya: `bg-surface-container-lowest border-t border-outline-variant`, flex responsif, tautan `text-on-surface-variant hover:text-primary`.

## 7. Konten & Bahasa

- Semua teks UI Bahasa Indonesia; istilah: Laporan/Aduan, Tiket, Petugas Lapangan, Armada (Tossa, Dump Truck), DLH, TPS/TPST/TPA Bakung, Bank Sampah, Kecamatan/Kelurahan.
- Wilayah contoh: Way Halim, Kedaton, Sukarame, Teluk Betung Selatan, Tanjung Karang, Enggal, Kemiling, Rajabasa, Panjang.
- Waktu format `08:15 WIB`; volume `1.8 m³`/`Ton`; uang `Rp 3.500 / Kg`.
- Peran Pimpinan **read-only** (tampilkan lencana "Mode Baca Murni / Read-Only", FR-14).
- Data di halaman demo boleh dummy, tapi angka KPI harus konsisten antarhalaman (mis. 1,428 laporan, 94.8% penyelesaian, median verifikasi 24 menit, 342.8 Ton).

## 8. Checklist Sebelum Selesai

- [ ] Tailwind config & font terpasang, hanya memakai token warna design system.
- [ ] Status memakai palet semantik bagian 4.
- [ ] Footer wajib bagian 6 ada dan teksnya persis.
- [ ] Responsif (mobile 380px tanpa scroll horizontal, tabel dibungkus `overflow-x-auto`).
- [ ] Interaksi dasar berfungsi (ganti role, modal buka/tutup, toast).
- [ ] Aksi tolak memakai alasan wajib (FR-07).
