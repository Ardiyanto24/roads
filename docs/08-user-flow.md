# 08 — User Flow

Dokumentasi alur perjalanan pengguna secara lengkap untuk sisi siswa dan tentor.

---

## Alur Siswa

### FL-S-01: Login

```
Buka aplikasi
  └─> Halaman login (/login)
        ├─> Input username & password
        ├─> [GAGAL] Tampilkan pesan error → tetap di /login
        └─> [BERHASIL] Redirect ke /siswa/dashboard
```

### FL-S-02: Memilih dan Memulai Paket

```
Dashboard (/siswa/dashboard)
  └─> Tap kartu paket atau menu "Paket" (/siswa/paket)
        └─> Pilih paket dari daftar
              ├─> [Belum pernah dikerjakan]
              │     └─> Buat sesi baru → buat baris jawaban untuk semua soal
              │           └─> Masuk halaman pengerjaan (/siswa/paket/[id]/kerjakan)
              └─> [Ada sesi berlangsung]
                    └─> Lanjutkan sesi lama → muat jawaban tersimpan
                          └─> Masuk halaman pengerjaan (/siswa/paket/[id]/kerjakan)
```

### FL-S-03: Mengerjakan Soal

```
Halaman pengerjaan (/siswa/paket/[id]/kerjakan)
  └─> Soal pertama ditampilkan secara default
        ├─> Tap pilihan jawaban
        │     └─> Pilihan terpilih di-highlight → auto-save ke database (background)
        ├─> Navigasi antar soal
        │     ├─> Tap tombol "Selanjutnya" atau "Sebelumnya"
        │     └─> Tap nomor soal di panel navigasi → loncat langsung ke soal tersebut
        └─> Ulangi untuk soal berikutnya
```

### FL-S-04: Submit Jawaban

```
Halaman pengerjaan
  └─> Tap tombol "Submit"
        ├─> [Ada soal belum dijawab]
        │     └─> Dialog konfirmasi: "Masih ada [N] soal belum dijawab. Tetap submit?"
        │           ├─> [Batal] → kembali ke pengerjaan
        │           └─> [Tetap Submit] → proses penilaian
        └─> [Semua soal dijawab]
              └─> Dialog konfirmasi: "Submit jawaban sekarang?"
                    ├─> [Batal] → kembali ke pengerjaan
                    └─> [Submit] → proses penilaian
                          └─> Hitung skor → update sesi → redirect ke halaman hasil
```

### FL-S-05: Melihat Hasil dan Pembahasan

```
Halaman hasil (/siswa/paket/[id]/hasil/[sesi_id])
  └─> Lihat skor, jumlah benar/salah
        ├─> Tap "Lihat Pembahasan"
        │     └─> Halaman pembahasan (/siswa/paket/[id]/pembahasan/[sesi_id])
        │           └─> Review semua soal + kunci + penjelasan
        │                 └─> Tap "Kembali ke Dashboard" → /siswa/dashboard
        └─> Tap "Kembali ke Dashboard" → /siswa/dashboard
```

### FL-S-06: Mengerjakan Ulang Paket

```
Dashboard atau halaman paket
  └─> Pilih paket yang sudah pernah dikerjakan
        └─> Status: nilai terakhir + tombol "Kerjakan Lagi"
              └─> Tap "Kerjakan Lagi" → buat sesi baru
                    └─> Masuk halaman pengerjaan dengan lembar jawaban kosong
```

### FL-S-07: Melihat Riwayat

```
Dashboard (/siswa/dashboard)
  └─> Tap menu "Riwayat" (/siswa/riwayat)
        └─> Lihat grafik nilai + tabel semua sesi
              └─> Tap baris sesi → lihat kembali halaman pembahasan sesi tersebut
```

---

## Alur Tentor

### FL-T-01: Login

```
Buka aplikasi
  └─> Halaman login (/login)
        └─> [BERHASIL] Redirect ke /tentor/dashboard
```

### FL-T-02: Membuat Paket Baru

```
Dashboard (/tentor/dashboard)
  └─> Tap "Buat Paket Baru" → /tentor/paket/buat

      [Langkah 1 — Informasi Paket]
        └─> Isi nama paket, pilih tipe (Paket/Try Out), pilih mapel (IPA/IPS)
              └─> Tap "Lanjut ke Upload Soal"

      [Langkah 2 — Upload Soal]
        └─> Upload file JSON atau CSV
              ├─> [Validasi gagal] → tampilkan pesan error spesifik per soal
              └─> [Validasi berhasil] → tampilkan tabel preview soal
                    ├─> Edit teks soal jika diperlukan (inline edit)
                    └─> Tap "Lanjut ke Upload Gambar"

      [Langkah 3 — Upload Gambar]
        └─> Sistem tampilkan daftar soal yang memerlukan gambar
              ├─> [Tidak ada soal bergambar] → langsung ke langkah 4
              └─> Upload gambar per soal per bagian (soal, A, B, C, D, pembahasan)
                    └─> Tap "Lanjut ke Review"

      [Langkah 4 — Review & Simpan]
        └─> Lihat ringkasan paket
              ├─> Tap "Simpan sebagai Draft" → is_active = false
              └─> Tap "Simpan & Aktifkan" → is_active = true → paket langsung terlihat siswa
```

### FL-T-03: Mengelola Paket yang Sudah Ada

```
Halaman kelola paket (/tentor/paket)
  └─> Lihat tabel semua paket
        ├─> Toggle status aktif/nonaktif langsung dari tabel
        ├─> Tap "Edit" → masuk ke halaman edit paket (langkah 1–4)
        └─> Tap "Hapus"
              └─> Dialog konfirmasi → konfirmasi → soft delete paket
```

### FL-T-04: Memantau Progres Siswa

```
Dashboard atau menu "Progres" → /tentor/progres
  └─> Lihat tabel rekap nilai semua siswa
        ├─> Filter berdasarkan paket / siswa / mapel
        ├─> Tap nama siswa → modal/halaman detail siswa
        │     └─> Lihat semua sesi + detail jawaban per soal
        ├─> Lihat tabel soal paling sering salah
        └─> Tap "Export CSV" → unduh file rekap nilai
```

### FL-T-05: Mengelola Akun Siswa

```
Menu "Siswa" → /tentor/siswa
  └─> Lihat tabel daftar semua siswa
        ├─> Tap "Tambah Siswa"
        │     └─> Isi form (nama, username, password, mapel)
        │           └─> Berhasil → tampilkan ringkasan akun → copy untuk diberikan ke siswa
        ├─> Tap nama siswa → halaman detail (/tentor/siswa/[id])
        │     └─> Lihat statistik + semua riwayat sesi
        ├─> Tap "Reset Password" → isi password baru → simpan
        └─> Tap "Nonaktifkan" → konfirmasi → is_active = false
```

---

## Diagram State Sesi Pengerjaan

```
[Dibuat]
    │
    ▼
[Berlangsung] ──── (auto-save setiap jawaban)
    │
    │ Submit
    ▼
[Selesai] ──── (tidak bisa kembali ke berlangsung)
```

## Diagram State Paket

```
[Draft] (is_active = false)
    │
    │ Aktifkan
    ▼
[Aktif] (is_active = true) ──── terlihat oleh siswa
    │
    │ Nonaktifkan
    ▼
[Nonaktif] (is_active = false) ──── tidak terlihat oleh siswa
    │
    │ Hapus
    ▼
[Dihapus] (soft delete) ──── data sesi & jawaban tetap tersimpan
```
