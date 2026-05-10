# 01 — System Architecture

## Overview

Platform latihan soal OSN SD adalah aplikasi web dua sisi — siswa dan tentor — yang dirancang untuk mendukung persiapan Olimpiade Sains Nasional tingkat Sekolah Dasar. Platform ini menyediakan lingkungan latihan soal yang terstruktur bagi siswa, sekaligus memberikan tentor kendali penuh atas konten dan pemantauan progres.

**Mata pelajaran yang didukung:** IPA dan IPS SD

**Skala awal:** < 20 siswa, dirancang extensible untuk musim OSN berikutnya

---

## Tujuan Sistem

- Menyediakan tempat latihan soal berbasis paket dan try out yang bisa diakses siswa kapan saja
- Memudahkan tentor dalam menginput soal secara massal dan memantau perkembangan setiap siswa
- Mendukung operasional jangka panjang lintas musim OSN tanpa perlu membangun ulang sistem

---

## Arsitektur Sistem

Platform menggunakan arsitektur **full-stack modern** dengan Next.js sebagai framework utama dan Supabase sebagai backend-as-a-service.

```
┌─────────────────────────────────────────────────────────┐
│                      CLIENT LAYER                        │
│                                                          │
│   Browser Siswa (Mobile)    Browser Tentor (Desktop)    │
└───────────────────┬──────────────────┬──────────────────┘
                    │                  │
┌───────────────────▼──────────────────▼──────────────────┐
│                    FRONTEND LAYER                        │
│                    Next.js (App Router)                  │
│                                                          │
│  /siswa/*                       /tentor/*                │
│  ├─ Dashboard siswa             ├─ Dashboard tentor      │
│  ├─ Daftar paket                ├─ Kelola paket          │
│  ├─ Pengerjaan soal             ├─ Buat / edit paket     │
│  ├─ Hasil & pembahasan          ├─ Progres siswa         │
│  └─ Riwayat progres             ├─ Manajemen siswa       │
│                                 └─ Detail siswa          │
│                                                          │
│  Middleware: proteksi rute berdasarkan role & is_active  │
└───────────────────────────┬─────────────────────────────┘
                            │
┌───────────────────────────▼─────────────────────────────┐
│                    BACKEND LAYER                         │
│                    Supabase                              │
│                                                          │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────┐ │
│  │  Auth       │  │  Database   │  │  Storage        │ │
│  │  (JWT)      │  │  PostgreSQL │  │  Gambar soal    │ │
│  └─────────────┘  └─────────────┘  └─────────────────┘ │
└─────────────────────────────────────────────────────────┘
```

---

## Tech Stack

| Lapisan | Teknologi | Alasan |
|---------|-----------|--------|
| Frontend | Next.js 14 (App Router) | SSR, routing matang, ekosistem React |
| Styling | Tailwind CSS | Utility-first, konsisten, cepat untuk development |
| Backend & Database | Supabase (PostgreSQL) | Auth + DB + Storage dalam satu platform, free tier cukup |
| Hosting | Vercel | Integrasi native dengan Next.js, free tier tersedia |
| File parsing | papaparse (CSV), native JSON.parse | Ringan, tidak butuh server khusus |
| Image optimization | Next.js Image component | Lazy loading, format modern (WebP) |

---

## Struktur Halaman

**Total: 13 halaman** (1 publik, 6 siswa, 7 tentor)

### Publik
- `/login` — halaman masuk untuk semua pengguna

### Sisi Siswa (`/siswa/*`)
- `/siswa/dashboard` — ringkasan progres dan daftar paket aktif
- `/siswa/paket` — daftar semua paket tersedia
- `/siswa/paket/[id]/kerjakan` — halaman pengerjaan soal dengan auto-save
- `/siswa/paket/[id]/hasil/[sesi_id]` — skor dan statistik setelah submit
- `/siswa/paket/[id]/pembahasan/[sesi_id]` — review soal dan kunci jawaban
- `/siswa/riwayat` — grafik progres dan tabel semua sesi

### Sisi Tentor (`/tentor/*`)
- `/tentor/dashboard` — metrik ringkasan dan aktivitas terbaru
- `/tentor/paket` — daftar semua paket dengan manajemen status
- `/tentor/paket/buat` — wizard 4 langkah membuat paket baru
- `/tentor/paket/[id]/edit` — edit paket yang sudah ada
- `/tentor/progres` — rekap nilai dan analitik soal
- `/tentor/siswa` — daftar dan manajemen akun siswa
- `/tentor/siswa/[id]` — detail profil dan riwayat sesi satu siswa

---

## Database

Lima tabel utama di PostgreSQL via Supabase:

| Tabel | Fungsi |
|-------|--------|
| `users` | Semua pengguna (siswa & tentor), dibedakan via kolom `role` |
| `paket` | Paket soal dan try out yang dibuat tentor |
| `soal` | Soal yang terikat langsung ke paket, termasuk URL gambar |
| `sesi` | Setiap attempt pengerjaan siswa (satu baris per attempt) |
| `jawaban` | Jawaban siswa per soal per sesi, diupdate via auto-save |

Row Level Security (RLS) diaktifkan di semua tabel. Siswa hanya bisa mengakses data miliknya sendiri.

---

## Sistem Auth

- Dikelola sepenuhnya oleh Supabase Auth
- Login dengan username dan password (tidak ada registrasi mandiri)
- Semua akun dibuat oleh tentor
- Session berbasis JWT, berlaku 7 hari, auto-refresh
- Proteksi rute di level middleware Next.js berdasarkan `role` dan `is_active`

---

## Alur Data Utama

### Alur pengerjaan soal (auto-save)

```
Siswa pilih jawaban
  → Optimistic UI update (langsung tampil terpilih)
  → PATCH /jawaban → update jawaban_siswa di database
  → Jika gagal → retry otomatis saat koneksi kembali
```

### Alur submit dan penilaian

```
Siswa klik Submit
  → Hitung is_benar untuk semua jawaban
  → Update sesi: skor, total_benar, status = selesai, selesai_at
  → Redirect ke halaman hasil
```

### Alur input soal oleh tentor

```
Tentor upload JSON/CSV
  → Parse & validasi di client (papaparse / JSON.parse)
  → Preview di tabel — tentor bisa inline edit
  → Upload gambar ke Supabase Storage (signed URL)
  → Insert soal + URL gambar ke database
  → Aktifkan paket → langsung terlihat oleh siswa
```

---

## Penyimpanan Gambar

```
Supabase Storage
  └── soal-images/
        └── {paket_id}/
              └── {soal_id}/
                    ├── soal.jpg
                    ├── pilihan_a.jpg
                    ├── pilihan_b.jpg
                    ├── pilihan_c.jpg
                    ├── pilihan_d.jpg
                    └── pembahasan.jpg
```

- Gambar diakses via public URL dari Supabase CDN
- Format yang didukung: `.jpg`, `.jpeg`, `.png`, `.webp`
- Ukuran maksimal: 5MB per gambar

---

## Desain Visual

- **Pendekatan:** Clean & playful — bersih dengan sentuhan ramah untuk siswa SD
- **Prioritas:** Mobile-first untuk sisi siswa, desktop-first untuk sisi tentor
- **Warna utama:** Biru-ungu (`#4F6EF7`) sebagai primary, amber (`#F59E0B`) untuk elemen gamified
- **Tipografi:** Inter, minimal 15px untuk teks soal
- **Komponen:** Pilihan jawaban sebagai tombol besar (mobile-friendly), navigasi soal via panel nomor di bagian bawah layar

---

## Keputusan Arsitektur Penting

| Keputusan | Implikasi |
|-----------|-----------|
| Supabase sebagai backend tunggal | Tidak perlu server terpisah, menyederhanakan deployment |
| Soal langsung terikat ke paket (tidak ada bank soal) | Alur tentor lebih simpel, soal tidak bisa dipakai lintas paket |
| Auto-save per jawaban | Tidak ada kehilangan progres, tidak perlu tombol "Simpan" |
| Semua attempt disimpan | Tentor bisa melihat perkembangan siswa dari waktu ke waktu |
| RLS di semua tabel | Keamanan data terjaga di level database, bukan hanya di aplikasi |
| Kunci jawaban tidak dikirim ke browser selama pengerjaan | Mencegah siswa melihat kunci via DevTools sebelum submit |

---

## Referensi Dokumen

| Dokumen | Isi |
|---------|-----|
| `02-decision-log.md` | Semua keputusan desain beserta alasannya |
| `03-data-schema.md` | Struktur tabel database dan format import soal |
| `04-auth-specification.md` | Sistem autentikasi, role, dan proteksi rute |
| `05-student-feature-specification.md` | Spesifikasi fitur sisi siswa |
| `06-teacher-feature-specification.md` | Spesifikasi fitur sisi tentor |
| `07-system-feature-specification.md` | Fitur sistem lintas sisi |
| `08-user-flow.md` | Alur perjalanan pengguna siswa dan tentor |
| `09-user-interface.md` | Sistem desain, komponen, dan spesifikasi UI |
| `10-project-structure.md` | Struktur folder, konvensi penamaan, path semua file |
