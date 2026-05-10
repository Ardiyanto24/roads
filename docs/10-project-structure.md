# 10 — Project Structure

Dokumentasi lengkap struktur folder dan file project Roads. Dokumen ini adalah rujukan utama untuk navigasi codebase — setiap path yang disebutkan di dokumen lain mengacu pada struktur ini.

**Project name:** roads
**Package manager:** npm
**Framework:** Next.js 14 (App Router)

---

## Struktur Lengkap

```
roads/
├── GEMINI.md                          # Konteks utama untuk Gemini CLI — dibaca otomatis
├── .gemini/
│   └── settings.json                  # Konfigurasi tool Gemini CLI
│
├── scripts/
│   ├── post-write.sh                  # Auto lint + format setelah file ditulis
│   └── auto-commit.sh                 # Auto commit dengan pesan terstruktur
│
├── .husky/
│   ├── pre-commit                     # Lint + type check sebelum commit
│   └── commit-msg                     # Validasi format pesan commit
│
├── docs/                              # Semua dokumen spesifikasi
│   ├── 01-system-architecture.md
│   ├── 02-decision-log.md
│   ├── 03-data-schema.md
│   ├── 04-auth-specification.md
│   ├── 05-student-feature-specification.md
│   ├── 06-teacher-feature-specification.md
│   ├── 07-system-feature-specification.md
│   ├── 08-user-flow.md
│   ├── 09-user-interface.md
│   └── 10-project-structure.md        # Dokumen ini
│
├── public/
│   └── fonts/                         # Font Inter (self-hosted)
│
├── supabase/
│   ├── config.toml
│   └── migrations/
│       ├── 001_create_users.sql
│       ├── 002_create_paket.sql
│       ├── 003_create_soal.sql
│       ├── 004_create_sesi.sql
│       ├── 005_create_jawaban.sql
│       └── 006_rls_policies.sql
│
├── src/
│   ├── app/                           # Next.js App Router
│   ├── components/                    # Komponen React
│   ├── hooks/                         # Custom React hooks
│   ├── lib/                           # Utilities & konfigurasi
│   └── types/                         # TypeScript type definitions
│
├── .env.local                         # Environment variables (TIDAK di-commit)
├── .env.example                       # Template env untuk developer baru
├── .gitignore
├── next.config.js
├── tailwind.config.js
├── tsconfig.json
└── package.json
```

---

## src/app/ — Halaman (Next.js App Router)

Setiap folder di dalam `app/` merepresentasikan satu rute. Kode halaman selalu di file `page.tsx`. Layout bersama disimpan di `layout.tsx`.

```
src/app/
├── layout.tsx                         # Root layout — font, metadata global
├── page.tsx                           # Redirect ke /login
├── middleware.ts                      # Proteksi rute berdasarkan role & is_active
│
├── login/
│   └── page.tsx                       # P-00: Halaman login
│
├── siswa/
│   ├── layout.tsx                     # Layout siswa: bottom nav mobile
│   ├── dashboard/
│   │   └── page.tsx                   # P-S-01: Dashboard siswa
│   ├── paket/
│   │   ├── page.tsx                   # P-S-02: Daftar paket
│   │   └── [paket_id]/
│   │       ├── kerjakan/
│   │       │   └── page.tsx           # P-S-03: Pengerjaan soal
│   │       ├── hasil/
│   │       │   └── [sesi_id]/
│   │       │       └── page.tsx       # P-S-04: Hasil sesi
│   │       └── pembahasan/
│   │           └── [sesi_id]/
│   │               └── page.tsx       # P-S-05: Pembahasan
│   └── riwayat/
│       └── page.tsx                   # P-S-06: Riwayat & progres
│
└── tentor/
    ├── layout.tsx                     # Layout tentor: sidebar desktop
    ├── dashboard/
    │   └── page.tsx                   # P-T-01: Dashboard tentor
    ├── paket/
    │   ├── page.tsx                   # P-T-02: Kelola paket
    │   ├── buat/
    │   │   └── page.tsx               # P-T-03: Buat paket baru (wizard 4 langkah)
    │   └── [paket_id]/
    │       └── edit/
    │           └── page.tsx           # P-T-04: Edit paket
    ├── progres/
    │   └── page.tsx                   # P-T-05: Progres siswa
    └── siswa/
        ├── page.tsx                   # P-T-06: Manajemen siswa
        └── [user_id]/
            └── page.tsx               # P-T-07: Detail siswa
```

---

## src/components/ — Komponen React

```
src/components/
├── ui/                                # Komponen dasar, tidak terikat domain
│   ├── Button.tsx                     # Semua varian tombol (primer, sekunder, bahaya)
│   ├── Badge.tsx                      # Badge status (Paket, Try Out, IPA, IPS, dll)
│   ├── Card.tsx                       # Wrapper kartu dengan border & radius
│   └── Modal.tsx                      # Dialog konfirmasi & modal umum
│
├── siswa/                             # Komponen khusus sisi siswa
│   ├── PaketCard.tsx                  # Kartu paket di dashboard & daftar paket
│   ├── SoalView.tsx                   # Tampilan soal: teks + gambar + tabel
│   ├── PilihanJawaban.tsx             # 4 tombol pilihan A-D dengan state
│   ├── NavigasiSoal.tsx               # Panel nomor soal di bawah layar
│   └── HasilCard.tsx                  # Kartu skor di halaman hasil
│
├── tentor/                            # Komponen khusus sisi tentor
│   ├── MetrikCard.tsx                 # Kartu angka di dashboard tentor
│   ├── TabelProgres.tsx               # Tabel rekap nilai semua siswa
│   ├── UploadSoal.tsx                 # Area drag-and-drop upload JSON/CSV
│   ├── PreviewSoal.tsx                # Tabel preview hasil parsing soal
│   └── UploadGambar.tsx               # Upload gambar per soal per bagian
│
└── layout/
    ├── BottomNav.tsx                  # Navigasi bawah untuk siswa mobile
    └── Sidebar.tsx                    # Sidebar navigasi untuk tentor desktop
```

---

## src/hooks/ — Custom React Hooks

```
src/hooks/
├── useAutoSave.ts     # Menyimpan jawaban ke Supabase setiap kali pilihan berubah
│                      # Menangani retry jika koneksi terputus
├── useSesi.ts         # Mengelola sesi pengerjaan: deteksi sesi berlangsung,
│                      # inisiasi sesi baru, submit dan hitung skor
└── useAuth.ts         # Membaca session Supabase, mengekspos user & role
```

---

## src/lib/ — Utilities & Konfigurasi

```
src/lib/
├── supabase/
│   ├── client.ts      # Supabase client untuk browser (komponen client-side)
│   └── server.ts      # Supabase client untuk server (Server Components, API routes)
│
├── parseSoal.ts       # Parser file JSON dan CSV menjadi array objek soal
│                      # Validasi kolom wajib, kunci jawaban, jumlah soal
│
├── hitungSkor.ts      # Kalkulasi skor: round((total_benar / total_soal) * 100)
│                      # Update is_benar untuk setiap jawaban saat submit
│
└── exportCsv.ts       # Generate file CSV rekap nilai untuk didownload tentor
```

---

## src/types/ — TypeScript Types

```
src/types/
└── index.ts           # Semua type definitions:
                       #   User, Paket, Soal, Sesi, Jawaban
                       #   SoalImport (format dari file JSON/CSV)
                       #   Role ('siswa' | 'tentor')
                       #   Mapel ('IPA' | 'IPS')
                       #   TipePaket ('paket' | 'tryout')
                       #   StatusSesi ('berlangsung' | 'selesai')
```

---

## supabase/migrations/ — Migrasi Database

Dijalankan secara berurutan. Setiap file membuat satu tabel beserta indexnya.

```
supabase/migrations/
├── 001_create_users.sql       # Tabel users + index pada username & role
├── 002_create_paket.sql       # Tabel paket + index pada mapel & is_active
├── 003_create_soal.sql        # Tabel soal + index pada paket_id & nomor_urut
├── 004_create_sesi.sql        # Tabel sesi + index pada user_id & paket_id
├── 005_create_jawaban.sql     # Tabel jawaban + index pada sesi_id & soal_id
└── 006_rls_policies.sql       # Semua Row Level Security policies untuk 5 tabel
```

---

## Konvensi Penamaan

| Kategori | Konvensi | Contoh |
|----------|----------|--------|
| File komponen | PascalCase | `PaketCard.tsx`, `NavigasiSoal.tsx` |
| File hooks | camelCase dengan prefix `use` | `useAutoSave.ts`, `useSesi.ts` |
| File utilities | camelCase | `parseSoal.ts`, `hitungSkor.ts` |
| File halaman | lowercase Next.js convention | `page.tsx`, `layout.tsx` |
| Folder rute | lowercase kebab-case | `paket/`, `[paket_id]/` |
| Tabel database | snake_case | `users`, `sesi`, `jawaban` |
| Kolom database | snake_case | `paket_id`, `nomor_urut`, `is_benar` |
| Environment variables | SCREAMING_SNAKE_CASE | `NEXT_PUBLIC_SUPABASE_URL` |

---

## Environment Variables

Variabel yang diperlukan di `.env.local`:

```bash
# Supabase
NEXT_PUBLIC_SUPABASE_URL=https://xxx.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=xxx
SUPABASE_SERVICE_ROLE_KEY=xxx      # Hanya untuk server-side, jangan expose ke client
```

Template tersedia di `.env.example` tanpa nilai yang sebenarnya.

---

## Aturan Import

- Gunakan path alias `@/` untuk import dari dalam `src/`
- Contoh: `import { Button } from '@/components/ui/Button'`
- Konfigurasi alias ada di `tsconfig.json` dan `next.config.js`
- Tidak ada relative import yang lebih dari 2 level (`../../`) — gunakan alias
