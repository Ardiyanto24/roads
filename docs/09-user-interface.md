# 09 — User Interface Specification

Dokumentasi sistem desain dan spesifikasi tampilan antarmuka platform latihan soal OSN SD.

---

## Prinsip Desain

- **Clean & Playful** — tampilan bersih dengan sentuhan elemen yang ramah untuk siswa SD tanpa terasa kekanak-kanakan
- **Mobile-first** — sisi siswa dirancang prioritas untuk layar HP, sisi tentor untuk desktop
- **Konsistensi** — komponen yang sama digunakan berulang di seluruh platform

---

## Warna

### Palet Utama

| Nama | Hex | Penggunaan |
|------|-----|------------|
| Primary | `#4F6EF7` | Tombol utama, pilihan terpilih, highlight aktif |
| Accent | `#7C3AED` | Elemen dekoratif, badge tipe Try Out |
| Warning / Gamified | `#F59E0B` | Skor, pencapaian, soal belum dijawab |
| Success | `#10B981` | Jawaban benar, paket selesai, konfirmasi berhasil |
| Danger | `#EF4444` | Jawaban salah, error, aksi destruktif |
| Background | `#F8F7FF` | Latar halaman utama |
| Surface | `#FFFFFF` | Latar kartu dan komponen |

### Warna Teks

| Nama | Hex | Penggunaan |
|------|-----|------------|
| Primary text | `#1A1A2E` | Teks utama, judul |
| Secondary text | `#6B7280` | Label, keterangan, placeholder |
| Inverse text | `#FFFFFF` | Teks di atas tombol berwarna |

---

## Tipografi

Font: **Inter** (Google Fonts) — bersih, mudah dibaca di layar kecil.

| Peran | Ukuran | Weight | Penggunaan |
|-------|--------|--------|------------|
| Heading 1 | 24px | 700 | Judul halaman |
| Heading 2 | 18px | 600 | Judul seksi, nama paket |
| Heading 3 | 16px | 600 | Sub-judul, label kartu |
| Body | 15px | 400 | Teks soal, konten utama |
| Small | 13px | 400 | Caption, label, metadata |
| Tiny | 11px | 500 | Badge, status pill |

**Line height:** 1.6 untuk body, 1.3 untuk heading.

---

## Border Radius

| Nilai | Penggunaan |
|-------|------------|
| `8px` | Input field, chip, tombol kecil |
| `14px` | Kartu paket, kartu soal, panel |
| `20px` | Tombol utama (CTA) |
| `99px` | Badge, status pill, label |

---

## Komponen

### Tombol

**Tombol Primer (CTA)**
- Background: Primary `#4F6EF7`
- Teks: Putih, 14px, weight 500
- Border radius: 20px
- Padding: 10px 24px
- Contoh: "Mulai Latihan", "Submit Jawaban", "Simpan & Aktifkan"

**Tombol Sekunder**
- Background: Transparan
- Border: 1px solid `#D1D5DB`
- Teks: Primary text, 14px
- Border radius: 20px
- Contoh: "Kembali", "Lihat Pembahasan", "Batal"

**Tombol Bahaya**
- Background: `#EF4444`
- Teks: Putih
- Contoh: "Hapus Paket", "Nonaktifkan Akun"

### Badge & Status Pill

| Status | Background | Teks |
|--------|-----------|------|
| Paket | `#EEF2FF` | `#4338CA` |
| Try Out | `#F5F3FF` | `#6D28D9` |
| IPA | `#ECFDF5` | `#065F46` |
| IPS | `#FFF7ED` | `#92400E` |
| Selesai | `#F0FDF4` | `#166534` |
| Berlangsung | `#FFFBEB` | `#92400E` |
| Belum dikerjakan | `#F9FAFB` | `#6B7280` |
| Aktif | `#ECFDF5` | `#065F46` |
| Nonaktif | `#FEF2F2` | `#991B1B` |

### Kartu Paket (Mobile)

```
┌─────────────────────────────────┐
│ Paket IPA — Seri 1    [Paket]  │
│ 10 soal · IPA                   │
│                                  │
│ Nilai terakhir: 80    [Kerjakan]│
└─────────────────────────────────┘
```

- Border radius: 14px
- Border: 0.5px `#E5E7EB`
- Background: `#FFFFFF`
- Shadow: tidak ada
- Padding: 16px

### Pilihan Jawaban Soal

**State: Belum dipilih**
- Background: `#FFFFFF`
- Border: 1px `#E5E7EB`
- Border radius: 10px
- Padding: 12px 14px

**State: Terpilih**
- Background: `#EEF2FF`
- Border: 2px `#4F6EF7`
- Teks: `#3730A3`, weight 500

**State: Benar (di halaman pembahasan)**
- Background: `#F0FDF4`
- Border: 2px `#10B981`
- Teks: `#065F46`

**State: Salah (di halaman pembahasan)**
- Background: `#FEF2F2`
- Border: 2px `#EF4444`
- Teks: `#991B1B`

### Panel Navigasi Soal

- Ditampilkan di bagian bawah halaman pengerjaan
- Scroll horizontal untuk Try Out (60 soal)
- Setiap tombol nomor: 36×36px, border radius 8px

| State | Background | Border | Teks |
|-------|-----------|--------|------|
| Belum dijawab | `#F3F4F6` | none | `#6B7280` |
| Sudah dijawab | `#EEF2FF` | none | `#4F6EF7` |
| Aktif | `#4F6EF7` | none | `#FFFFFF` |
| Benar (pembahasan) | `#10B981` | none | `#FFFFFF` |
| Salah (pembahasan) | `#EF4444` | none | `#FFFFFF` |

---

## Layout & Navigasi

### Sisi Siswa (Mobile-first)

**Bottom Navigation Bar** (selalu terlihat di bagian bawah layar):
- Dashboard (ikon rumah)
- Paket (ikon buku)
- Riwayat (ikon grafik)

Saat berada di halaman pengerjaan soal, bottom nav digantikan oleh panel navigasi soal.

**Header halaman:**
- Tinggi: 56px
- Konten: judul halaman (kiri), ikon profil / keluar (kanan)

### Sisi Tentor (Desktop-first)

**Sidebar navigasi** (lebar 240px):
- Dashboard
- Kelola Paket
- Progres Siswa
- Manajemen Siswa
- Keluar

Pada layar < 768px, sidebar berubah menjadi bottom navigation dengan 4 ikon.

**Area konten utama:**
- Max-width: 1200px
- Padding: 24px (desktop), 16px (mobile)

---

## Inventaris Halaman

### Sisi Bersama

| Kode | Rute | Nama Halaman |
|------|------|-------------|
| P-00 | `/login` | Login |

### Sisi Siswa

| Kode | Rute | Nama Halaman |
|------|------|-------------|
| P-S-01 | `/siswa/dashboard` | Dashboard siswa |
| P-S-02 | `/siswa/paket` | Daftar paket |
| P-S-03 | `/siswa/paket/[id]/kerjakan` | Pengerjaan soal |
| P-S-04 | `/siswa/paket/[id]/hasil/[sesi_id]` | Hasil sesi |
| P-S-05 | `/siswa/paket/[id]/pembahasan/[sesi_id]` | Pembahasan |
| P-S-06 | `/siswa/riwayat` | Riwayat & progres |

### Sisi Tentor

| Kode | Rute | Nama Halaman |
|------|------|-------------|
| P-T-01 | `/tentor/dashboard` | Dashboard tentor |
| P-T-02 | `/tentor/paket` | Kelola paket |
| P-T-03 | `/tentor/paket/buat` | Buat paket baru |
| P-T-04 | `/tentor/paket/[id]/edit` | Edit paket |
| P-T-05 | `/tentor/progres` | Progres siswa |
| P-T-06 | `/tentor/siswa` | Manajemen siswa |
| P-T-07 | `/tentor/siswa/[id]` | Detail siswa |

---

## Responsivitas

| Komponen | Mobile (<640px) | Desktop (>1024px) |
|----------|----------------|-------------------|
| Pilihan jawaban | Full width, vertikal | Full width, vertikal |
| Panel navigasi soal | Scroll horizontal | Scroll horizontal |
| Kartu paket | Full width | Grid 2 kolom |
| Tabel rekap nilai | Scroll horizontal | Full width |
| Sidebar tentor | Bottom navigation | Sidebar kiri |
| Gambar soal | Tap to zoom | Tap to zoom |

---

## Aksesibilitas

- Semua tombol memiliki label yang deskriptif
- Kontras warna minimal 4.5:1 untuk teks normal
- Ukuran tap target minimal 44×44px untuk mobile
- Gambar memiliki alt text yang deskriptif
- Form memiliki label yang terhubung ke input
