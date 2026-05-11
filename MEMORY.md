# MEMORY.md — Roads Platform

> File ini adalah memori lintas sesi Claude Code.
> Baca file ini di awal setiap sesi baru sebelum melakukan apapun.
> Detail keputusan teknis, daftar file, dan catatan sesi lama ada di MEMORY-ARCHIVE.md.
> Update file ini di akhir setiap sesi sesuai panduan di MEMORY-GUIDE.md.

---

## Status Project

**Fase aktif:** Fase 1 — Setup & Fondasi
**Progress:** Task 1.1 s/d 1.8 selesai
**Task terakhir selesai:** 1.8 — Halaman Login (11/05/2026)
**Task sedang dikerjakan:** —
**Task selanjutnya:** 2.1 — Komponen UI Dasar Siswa
**Tanggal update terakhir:** 11/05/2026

---

## Progress Per Task

### FASE 1 — Setup & Fondasi

| Task | Status | Tanggal | Catatan |
|------|--------|---------|---------|
| 1.1 — Inisialisasi Struktur Project | ✅ Selesai | 10/05/2026 | Semua folder sesuai docs/10-project-structure.md sudah dibuat |
| 1.2 — Init Next.js dan Dependencies | ✅ Selesai | 10/05/2026 | Next.js 16.2.6 + TypeScript strict + Tailwind v4 + ESLint + path alias @/ |
| 1.3 — Setup Supabase Project | ✅ Selesai | 10/05/2026 | Project via console, credentials di .env, deps supabase-js + ssr terinstall |
| 1.4 — Tulis Migration SQL | ✅ Selesai | 10/05/2026 | 8 file migration (001-008): users, paket, soal, sesi, jawaban, RLS, fix recursion, delta v2 |
| 1.5 — Jalankan Migration | ✅ Selesai | 10/05/2026 | Migration sudah dieksekusi |
| 1.6 — Setup Supabase Client | ✅ Selesai | 11/05/2026 | Supabase browser & server client + types |
| 1.7 — Middleware Proteksi Rute | ✅ Selesai | 11/05/2026 | src/middleware.ts, redirect by role & is_active |
| 1.8 — Halaman Login | ✅ Selesai | 11/05/2026 | Server + client component + Button UI + AKUN-TEST.md |

### FASE 2 — Sisi Siswa

| Task | Status | Tanggal | Catatan |
|------|--------|---------|---------|
| 2.1 — Komponen UI Dasar Siswa | ⏳ Belum | — | — |
| 2.2 — Dashboard Siswa | ⏳ Belum | — | — |
| 2.3 — Daftar Paket Siswa | ⏳ Belum | — | — |
| 2.4 — Hook useAutoSave dan useSesi | ⏳ Belum | — | — |
| 2.5 — Halaman Pengerjaan Soal | ⏳ Belum | — | — |
| 2.6 — Halaman Hasil dan Pembahasan | ⏳ Belum | — | — |
| 2.7 — Halaman Riwayat & Progres | ⏳ Belum | — | — |

### FASE 3 — Sisi Tentor

| Task | Status | Tanggal | Catatan |
|------|--------|---------|---------|
| 3.1 — Layout dan Komponen UI Tentor | ⏳ Belum | — | — |
| 3.2 — Dashboard Tentor | ⏳ Belum | — | — |
| 3.3 — Parser Import Soal | ⏳ Belum | — | — |
| 3.4 — Wizard Buat Paket (Langkah 1 & 2) | ⏳ Belum | — | — |
| 3.5 — Wizard Buat Paket (Langkah 3 & 4) | ⏳ Belum | — | — |
| 3.6 — Kelola Paket | ⏳ Belum | — | — |
| 3.7 — Progres Siswa dan Export CSV | ⏳ Belum | — | — |
| 3.8 — Manajemen Siswa | ⏳ Belum | — | — |

### FASE 4 — Finalisasi

| Task | Status | Tanggal | Catatan |
|------|--------|---------|---------|
| 4.1 — Setup Husky dan Scripts | ⏳ Belum | — | — |
| 4.2 — Soft Delete Migration | ⏳ Belum | — | — |
| 4.3 — Audit Keamanan | ⏳ Belum | — | — |
| 4.4 — Optimasi Mobile | ⏳ Belum | — | — |
| 4.5 — Deploy ke Vercel | ⏳ Belum | — | — |

---

## Masalah Terbuka

*Tidak ada masalah terbuka saat ini.*

---

## Catatan Sesi Terakhir

**Sesi [11/05/2026] — Task 1.6 sampai 1.8**
- Task yang selesai: 1.6 (Supabase Client & Types), 1.7 (Middleware), 1.8 (Login + Button)
- Keputusan penting: middleware ditempatkan di src/middleware.ts (bukan src/app/); login pakai email via Supabase Auth
- Masalah ditemukan: migration harus dijalankan manual via Supabase Dashboard SQL Editor sebelum login bisa digunakan
- Untuk sesi berikutnya: mulai dari Task 2.1 — Komponen UI Dasar Siswa