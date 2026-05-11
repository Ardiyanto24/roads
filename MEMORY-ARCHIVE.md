# MEMORY-ARCHIVE.md — Roads Platform

> File ini menyimpan catatan historis project yang tidak perlu dibaca setiap sesi.
> Jangan baca file ini di awal sesi — baca hanya jika ada pertanyaan spesifik
> tentang keputusan teknis lama, daftar file, atau catatan sesi sebelumnya.

---

## Keputusan Teknis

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

## Catatan Sesi Lama

**Sesi [11/05/2026] — Task 1.6 sampai 1.8**
- Task yang selesai: 1.6 (Supabase Client & Types), 1.7 (Middleware), 1.8 (Login + Button)
- Keputusan penting: middleware ditempatkan di src/middleware.ts (bukan src/app/); login pakai email via Supabase Auth
- Masalah ditemukan: migration harus dijalankan manual via Supabase Dashboard SQL Editor sebelum login bisa digunakan
- Untuk sesi berikutnya: mulai dari Task 2.1 — Komponen UI Dasar Siswa

**Sesi [10/05/2026] — Task 1.1 sampai 1.5**
- Task yang selesai: 1.1 (Struktur Project), 1.2 (Next.js + Dependencies), 1.3 (Supabase Setup), 1.4 (Migration SQL), 1.5 (Jalankan Migration)
- Keputusan penting: stack Next.js 16 + Tailwind v4; migration dijalankan manual via console
- Masalah ditemukan: tidak ada
- Untuk sesi berikutnya: mulai dari Task 1.6 — Setup Supabase Client