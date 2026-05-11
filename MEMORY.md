# MEMORY.md — Roads Platform

> File ini adalah memori lintas sesi Claude Code.
> Baca file ini di awal setiap sesi baru sebelum melakukan apapun.
> Update file ini di akhir setiap task sesuai panduan di MEMORY-GUIDE.md.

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
| 1.5 — Jalankan Migration | ✅ Selesai | 10/05/2026 | Migration sudah dieksekusi (tercatat di decision log D-35 s/d D-42) |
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

## Keputusan Teknis yang Sudah Dibuat

**[1.2] Pemilihan versi dan stack**
- Konteks: inisialisasi project Next.js
- Keputusan: Next.js 16.2.6 + React 19.2.4 + Tailwind v4 + TypeScript strict
- Alasan: Versi terbaru yang stabil saat project dimulai
- Dampak: package.json, tsconfig.json, next.config.ts, eslint.config.mjs, postcss.config.mjs

**[1.3] Inisialisasi Supabase via console**
- Konteks: setup Supabase project
- Keputusan: Inisialisasi via Supabase console, bukan CLI
- Alasan: Lebih cepat dan visual; CLI tidak terinstall di environment lokal
- Dampak: .env (NEXT_PUBLIC_SUPABASE_URL, NEXT_PUBLIC_SUPABASE_ANON_KEY)

**[1.4-1.5] Strategi migration SQL manual**
- Konteks: penulisan dan eksekusi migration database
- Keputusan: Migration SQL ditulis manual per tabel, bukan auto-generate
- Alasan: Kontrol penuh atas struktur, index, dan RLS policies dalam satu file
- Dampak: 8 file di supabase/migrations/ (001-008)

**[1.7] Middleware di src/middleware.ts (bukan di src/app/)**
- Konteks: middleware proteksi rute Next.js
- Keputusan: File ditempatkan di src/middleware.ts, bukan src/app/middleware.ts
- Alasan: Next.js App Router hanya membaca middleware dari src/middleware.ts
- Dampak: src/middleware.ts

**[1.8] Login menggunakan email via Supabase Auth**
- Konteks: autentikasi login
- Keputusan: Form login menggunakan input email, signInWithPassword dari Supabase Auth
- Alasan: Supabase Auth signInWithPassword membutuhkan parameter email, bukan username
- Dampak: src/app/login/_components/LoginForm.tsx, AKUN-TEST.md

---

## File yang Sudah Dibuat

- `package.json` — dependencies project (Task 1.2)
- `tsconfig.json` — TypeScript strict mode + path alias @/ (Task 1.2)
- `next.config.ts` — konfigurasi Next.js (Task 1.2)
- `postcss.config.mjs` — konfigurasi PostCSS/Tailwind (Task 1.2)
- `eslint.config.mjs` — konfigurasi ESLint (Task 1.2)
- `.env` — credentials Supabase (Task 1.3)
- `src/app/layout.tsx` — root layout Next.js (Task 1.2)
- `src/app/globals.css` — global styles Tailwind (Task 1.2)
- `supabase/migrations/001_create_users.sql` — tabel users (Task 1.4)
- `supabase/migrations/002_create_paket.sql` — tabel paket (Task 1.4)
- `supabase/migrations/003_create_soal.sql` — tabel soal (Task 1.4)
- `supabase/migrations/004_create_sesi.sql` — tabel sesi (Task 1.4)
- `supabase/migrations/005_create_jawaban.sql` — tabel jawaban (Task 1.4)
- `supabase/migrations/006_rls_policies.sql` — RLS policies (Task 1.4)
- `supabase/migrations/007_fix_users_recursion.sql` — fix infinite recursion (Task 1.4)
- `supabase/migrations/008_fixes_v2.sql` — delta perubahan v2 (Task 1.4)
- `docs/01-system-architecture.md` s/d `docs/10-project-structure.md` — 10 file spesifikasi (Task 1.1)
- `CLAUDE.md`, `MEMORY.md`, `MEMORY-GUIDE.md` — konfigurasi project (Task 1.1)
- `src/lib/supabase/client.ts` — Supabase browser client (Task 1.6)
- `src/lib/supabase/server.ts` — Supabase server client (Task 1.6)
- `src/types/index.ts` — TypeScript type definitions (Task 1.6)
- `src/middleware.ts` — middleware proteksi rute (Task 1.7)
- `src/app/login/page.tsx` — halaman login server component (Task 1.8)
- `src/app/login/_components/LoginForm.tsx` — form login client component (Task 1.8)
- `src/components/ui/Button.tsx` — komponen tombol reusable 3 varian (Task 1.8)
- `AKUN-TEST.md` — 2 akun test tentor & siswa (Task 1.7)

---

## Masalah Terbuka

*Tidak ada masalah terbuka saat ini.*

---

## Catatan Sesi Terakhir

**Sesi [11/05/2026] — Task 1.6 sampai 1.8**
- Task yang selesai: 1.6 (Supabase Client & Types), 1.7 (Middleware), 1.8 (Login + Button)
- Keputusan penting: middleware ditempatkan di src/middleware.ts (bukan src/app/); login pakai email via Supabase Auth
- Masalah ditemukan: migration harus dijalankan manual via Supabase Dashboard SQL Editor sebelum login bisa digunakan
- Untuk sesi berikutnya: mulai dari Task 2.1 — Komponen UI Dasar Siswa (PaketCard, SoalView, dll)