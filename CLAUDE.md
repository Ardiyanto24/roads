# CLAUDE.md — Roads Platform

Baca file ini sebelum melakukan apapun. Ini adalah sumber kebenaran tunggal untuk project ini.

---

## Identitas Project

- **Nama:** Roads
- **Deskripsi:** Platform latihan soal OSN SD untuk siswa dan tentor
- **Stack:** Next.js 14 (App Router) + Supabase + Tailwind CSS
- **Package manager:** npm
- **Bahasa:** TypeScript (strict mode)

---

## Dokumen Spesifikasi

### Aturan baca dokumen

- **Jangan baca semua dokumen di awal sesi**
- Baca **hanya dokumen yang disebutkan secara eksplisit** di prompt task yang sedang dikerjakan
- Jika prompt tidak menyebutkan dokumen tertentu, identifikasi **satu dokumen paling relevan** berdasarkan tabel di bawah, dan baca itu saja
- Dokumen lain dibaca **on-demand** — hanya jika muncul ketidakpastian spesifik saat menulis kode
- Setelah selesai membaca dokumen yang diperlukan, langsung kerjakan task tanpa membaca dokumen lain secara preventif

### Peta dokumen (referensi cepat)

| Dokumen | Berisi informasi tentang |
|---------|--------------------------|
| `docs/01-system-architecture.md` | Gambaran besar sistem, dependency antar layer |
| `docs/02-decision-log.md` | Keputusan teknis yang sudah dibuat, alasan di baliknya |
| `docs/03-data-schema.md` | Struktur tabel, kolom, tipe data |
| `docs/04-auth-specification.md` | Login, session, middleware, proteksi rute |
| `docs/05-student-feature-specification.md` | Fitur dan perilaku halaman sisi siswa |
| `docs/06-teacher-feature-specification.md` | Fitur dan perilaku halaman sisi tentor |
| `docs/07-system-feature-specification.md` | Auto-save, penilaian, parsing soal, export CSV |
| `docs/08-user-flow.md` | Navigasi dan alur perpindahan antar halaman |
| `docs/09-user-interface.md` | Design system, warna, komponen, styling |
| `docs/10-project-structure.md` | Struktur folder, lokasi file |

**Aturan wajib:** Jangan berasumsi tentang struktur, nama file, atau perilaku sistem. Jika ragu, verifikasi ke dokumen yang relevan — bukan ke semua dokumen.

---

### Wajib dibaca di awal setiap sesi baru

Sebelum mengerjakan task apapun di sesi baru, baca dua file ini — **hanya dua ini**:

1. `MEMORY.md` — status project terkini, task yang sudah selesai, masalah terbuka, dan catatan sesi terakhir
2. `CLAUDE.md` — file ini, untuk refresh konteks dan aturan

Setelah membaca, rangkum dalam 3 kalimat: fase apa yang aktif, task terakhir yang selesai, dan task apa yang akan dikerjakan. Tunggu konfirmasi pengguna sebelum mulai.

### Wajib dilakukan di akhir setiap sesi

Sebelum sesi ditutup, selalu usulkan update MEMORY.md sesuai panduan di `MEMORY-GUIDE.md`. Tampilkan draf update — jangan langsung tulis ke file sebelum pengguna konfirmasi.

---

## Struktur Folder Ringkas

```
roads/
├── src/
│   ├── app/                  # Halaman (Next.js App Router)
│   │   ├── middleware.ts     # Proteksi rute
│   │   ├── login/
│   │   ├── siswa/            # Semua halaman sisi siswa
│   │   └── tentor/           # Semua halaman sisi tentor
│   ├── components/
│   │   ├── ui/               # Komponen generik
│   │   ├── siswa/            # Komponen domain siswa
│   │   ├── tentor/           # Komponen domain tentor
│   │   └── layout/           # BottomNav, Sidebar
│   ├── hooks/                # useAutoSave, useSesi, useAuth
│   ├── lib/                  # supabase/, parseSoal, hitungSkor, exportCsv
│   └── types/                # index.ts — semua TypeScript types
├── supabase/migrations/      # SQL migrations bernomor urut
└── docs/                     # Semua dokumen spesifikasi
```

Struktur lengkap ada di `docs/10-project-structure.md` — baca hanya jika perlu membuat file baru atau mencari lokasi file.

---

## Konvensi Penulisan File Kode

**Setiap file kode wajib mengikuti format header berikut tanpa pengecualian:**

### Format Header

```typescript
// src/hooks/useAutoSave.ts

// Input:   soalId (string), jawabanSiswa (string), sesiId (string)
// Sistem:  Setiap kali jawabanSiswa berubah, kirim PATCH ke tabel jawaban
//          via Supabase. Jika gagal, masukkan ke antrian retry lokal.
//          Antrian diproses ulang saat koneksi kembali (online event).
// Output:  isSaving (boolean), lastSavedAt (Date | null), error (string | null)
// Koneksi: lib/supabase/client.ts, types/index.ts
```

### Aturan Header

1. **Baris pertama** — path file relatif dari root project, dalam bentuk komentar
2. **Baris kedua** — baris kosong
3. **Baris ketiga dan seterusnya** — blok komentar dengan empat bagian:
   - `Input:` — data apa yang diterima file ini (props, parameter, event)
   - `Sistem:` — cara kerja internal file ini, dijelaskan dalam 1–4 kalimat
   - `Output:` — data atau UI apa yang dihasilkan (return value, JSX, side effect)
   - `Koneksi:` — file lain yang diimport atau yang mengimport file ini
4. **Setelah header** — baris kosong, kemudian kode dimulai

### Contoh untuk berbagai tipe file

**React Component:**
```typescript
// src/components/siswa/PilihanJawaban.tsx

// Input:   pilihan (array 4 item), jawabanDipilih (string | null), onPilih (callback)
// Sistem:  Render 4 tombol pilihan A-D. Tombol yang dipilih diberi highlight biru.
//          Saat diklik, panggil onPilih dengan nilai pilihan ('A'|'B'|'C'|'D').
// Output:  JSX — 4 tombol pilihan jawaban dengan state visual terpilih/tidak
// Koneksi: types/index.ts, components/ui/Button.tsx
```

**Utility function:**
```typescript
// src/lib/hitungSkor.ts

// Input:   jawaban (array Jawaban[]), soal (array Soal[])
// Sistem:  Bandingkan jawaban_siswa dengan kunci_jawaban per soal.
//          Hitung skor dengan rumus: round((total_benar / total_soal) * 100).
// Output:  { skor: number, totalBenar: number, jawaban: Jawaban[] }
// Koneksi: types/index.ts
```

---

## Aturan Kode

### TypeScript
- Strict mode aktif — tidak ada `any`, tidak ada `@ts-ignore`
- Semua tipe didefinisikan di `src/types/index.ts`
- Gunakan type, bukan interface, kecuali untuk extending

### Komponen React
- Semua komponen adalah function component dengan TypeScript
- Props selalu diberi tipe eksplisit
- Gunakan `'use client'` hanya jika komponen butuh interaktivitas browser
- Server Components adalah default — tidak perlu directive

### Supabase
- Operasi browser → gunakan `lib/supabase/client.ts`
- Operasi server (Server Components, Route Handlers) → gunakan `lib/supabase/server.ts`
- Jangan pernah menggunakan `SUPABASE_SERVICE_ROLE_KEY` di client-side

### Styling
- Gunakan Tailwind CSS utility classes
- Tidak ada inline style kecuali untuk nilai dinamis
- Ikuti design system di `docs/09-user-interface.md`

### Import
- Selalu gunakan path alias `@/` dari root `src/`
- Tidak ada relative import lebih dari 1 level (`../` boleh, `../../` tidak)

---

## Flow Menulis File

Fokus Claude hanya pada **menulis kode yang benar**. Lint dan commit adalah tanggung jawab pengguna.

```
1. Tulis semua file yang diminta dalam satu task
2. Lanjut ke task berikutnya
```

### Di akhir setiap sesi

Sebelum menutup sesi, tampilkan daftar pesan commit untuk semua file yang ditulis dalam sesi ini, dalam urutan yang logis:

```
File yang siap di-commit:

git add src/types/index.ts
git commit -m "feat(types): definisikan semua TypeScript types"

git add src/lib/supabase/client.ts
git commit -m "feat(supabase): buat browser client"
```

**Jangan jalankan git apapun** — hanya tampilkan perintahnya. Pengguna yang menjalankan sendiri.

---

## Aturan Git Commit

**Satu file = satu commit.** Tidak ada pengecualian.

Format pesan commit:

```
<type>(<scope>): <deskripsi singkat dalam bahasa Indonesia>
```

| Type | Kapan digunakan |
|------|----------------|
| `feat` | File baru yang menambah fitur |
| `fix` | Perbaikan bug pada file yang sudah ada |
| `refactor` | Perubahan struktur kode tanpa mengubah perilaku |
| `style` | Perubahan styling atau tampilan |
| `docs` | File dokumentasi atau update komentar |
| `chore` | File konfigurasi, setup, atau dependencies |

---

## Hal yang Tidak Boleh Dilakukan

- Jangan membuat file di luar struktur yang sudah didefinisikan di `docs/10-project-structure.md`
- Jangan mengubah nama tabel atau kolom database tanpa membuat migration baru
- Jangan menggunakan `localStorage` — session dikelola Supabase Auth
- Jangan mengirim `SUPABASE_SERVICE_ROLE_KEY` ke client-side
- Jangan menampilkan sub-topik soal kepada siswa
- Jangan mengirim kunci jawaban ke browser sebelum siswa submit
- Jangan membuat file kode tanpa header yang lengkap sesuai konvensi di atas