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

Sebelum menulis atau mengedit kode apapun, baca dokumen yang relevan di folder `docs/`:

| Dokumen | Kapan dibaca |
|---------|-------------|
| `docs/01-system-architecture.md` | Selalu — gambaran besar sistem |
| `docs/02-decision-log.md` | Sebelum membuat keputusan teknis apapun |
| `docs/03-data-schema.md` | Saat mengerjakan database, query, atau tipe data |
| `docs/04-auth-specification.md` | Saat mengerjakan login, middleware, atau proteksi rute |
| `docs/05-student-feature-specification.md` | Saat mengerjakan halaman atau fitur sisi siswa |
| `docs/06-teacher-feature-specification.md` | Saat mengerjakan halaman atau fitur sisi tentor |
| `docs/07-system-feature-specification.md` | Saat mengerjakan auto-save, penilaian, parsing, atau export |
| `docs/08-user-flow.md` | Saat mengerjakan navigasi atau alur antar halaman |
| `docs/09-user-interface.md` | Saat mengerjakan tampilan, komponen, atau styling |
| `docs/10-project-structure.md` | Saat membuat file baru atau mencari lokasi file |

**Aturan wajib:** Jangan berasumsi tentang struktur, nama file, atau perilaku sistem. Selalu verifikasi ke dokumen.

### Wajib dibaca di awal setiap sesi baru

Sebelum mengerjakan task apapun di sesi baru, selalu baca dua file ini terlebih dahulu:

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

Struktur lengkap ada di `docs/10-project-structure.md`.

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

## Flow Wajib Setiap Menulis File

Setiap kali selesai menulis atau mengedit satu file, jalankan flow berikut **secara otomatis tanpa menunggu instruksi dari pengguna:**

```
1. Tulis file
2. Lint file  →  bash scripts/post-write.sh <path-file>
3. Jika lint GAGAL  →  perbaiki error, ulangi dari langkah 2
4. Jika lint PASS   →  commit file  →  bash scripts/auto-commit.sh <path-file> <type> <scope> <deskripsi>
5. Lanjut ke file berikutnya
```

**Jangan pernah:**
- Menunggu pengguna untuk trigger lint atau commit
- Menggabungkan beberapa file dalam satu commit
- Commit sebelum lint pass
- Lanjut ke file berikutnya sebelum file sekarang berhasil di-commit

**Jika lint gagal lebih dari 2 kali pada file yang sama**, berhenti dan laporkan error ke pengguna.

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