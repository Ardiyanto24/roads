# 06 — Teacher Feature Specification

Dokumentasi lengkap fitur-fitur pada sisi tentor platform latihan soal OSN SD.

---

## 1. Dashboard Tentor

**Rute:** `/tentor/dashboard`

### Komponen

**Kartu metrik ringkasan**
- Total siswa aktif (akun dengan `is_active = true` dan `role = siswa`)
- Total paket aktif
- Total sesi yang diselesaikan hari ini

**Daftar paket aktif**
- Semua paket dengan `is_active = true`
- Menampilkan: nama paket, mapel, tipe, jumlah siswa yang sudah mengerjakan
- Shortcut tombol "Lihat Progres" per paket

**Aktivitas terbaru**
- 10 sesi terbaru dari semua siswa
- Menampilkan: nama siswa, nama paket, waktu, skor

**Shortcut**
- Tombol "Buat Paket Baru" di bagian atas dashboard

---

## 2. Kelola Paket

**Rute:** `/tentor/paket`

### Komponen

**Tabel daftar paket**
- Kolom: nama paket, mapel, tipe, jumlah soal, status aktif, tanggal dibuat
- Filter berdasarkan: mapel (IPA/IPS), tipe (paket/tryout), status (aktif/nonaktif)
- Aksi per baris: Edit, Nonaktifkan/Aktifkan, Hapus

**Toggle status aktif**
- Mengubah `is_active` secara langsung dari tabel tanpa masuk ke halaman edit
- Konfirmasi sebelum menonaktifkan: "Paket yang nonaktif tidak akan terlihat oleh siswa."

**Hapus paket**
- Konfirmasi sebelum menghapus: "Menghapus paket juga akan menghapus semua soal di dalamnya. Data sesi dan jawaban siswa tetap tersimpan."
- Soft delete: paket ditandai `deleted`, tidak benar-benar dihapus dari database

**Tombol buat paket baru**
- Mengarahkan ke `/tentor/paket/buat`

---

## 3. Buat / Edit Paket

**Rute:** `/tentor/paket/buat` dan `/tentor/paket/[paket_id]/edit`

### Langkah 1 — Informasi Paket

Form sederhana:
- **Nama paket** — teks bebas, contoh: "Try Out IPA — Simulasi 1"
- **Tipe** — pilihan: Paket (10 soal) / Try Out (60 soal)
- **Mapel** — pilihan: IPA / IPS
- Tombol "Lanjut ke Upload Soal"

### Langkah 2 — Upload Soal

**Area upload file**
- Drag-and-drop atau klik untuk memilih file
- Format yang diterima: `.json` dan `.csv`
- Setelah file dipilih, sistem memvalidasi format dan menampilkan preview

**Validasi sebelum parsing:**
- File harus berformat JSON array atau CSV dengan header yang sesuai
- Semua kolom wajib harus terisi: `nomor_urut`, `pertanyaan`, `pilihan_a` s/d `pilihan_d`, `kunci_jawaban`
- `kunci_jawaban` harus bernilai `A`, `B`, `C`, atau `D`
- Jumlah soal harus sesuai tipe: 10 untuk Paket, 60 untuk Try Out
- Jika ada error → tampilkan pesan error spesifik per baris/soal

**Tabel preview hasil parsing**
- Menampilkan semua soal yang berhasil diparsing
- Kolom: no, pertanyaan (dipotong 80 karakter), kunci, sub-topik, status gambar
- Status gambar: ikon centang hijau jika `ada_gambar_* = false`, ikon upload kuning jika `ada_gambar_* = true`
- Tentor bisa mengedit teks soal langsung di tabel (inline edit) sebelum menyimpan

### Langkah 3 — Upload Gambar

- Sistem menampilkan daftar soal yang memerlukan gambar (berdasarkan kolom `ada_gambar_*`)
- Setiap soal yang memerlukan gambar memiliki tombol upload per bagian (soal, A, B, C, D, pembahasan)
- Preview gambar setelah upload
- Gambar yang belum diupload diberi status "Belum diupload" berwarna kuning
- Soal tanpa gambar dilewati otomatis

**Aturan gambar:**
- Format: `.jpg`, `.jpeg`, `.png`, `.webp`
- Ukuran maksimal: 5MB per gambar
- Gambar disimpan ke Supabase Storage dengan path: `soal-images/{paket_id}/{soal_id}/{bagian}.ext`

### Langkah 4 — Review & Simpan

- Ringkasan: nama paket, tipe, mapel, jumlah soal, jumlah soal bergambar
- Daftar soal yang masih kekurangan gambar (warning, bukan error — paket tetap bisa disimpan)
- Pilihan: **"Simpan sebagai Draft"** (is_active = false) atau **"Simpan & Aktifkan"** (is_active = true)

---

## 4. Progres Siswa

**Rute:** `/tentor/progres`

### Komponen

**Filter utama**
- Filter berdasarkan: paket, siswa, mapel
- Kombinasi filter bisa digunakan bersamaan

**Tabel rekap nilai per paket**
- Baris: nama siswa
- Kolom: attempt ke-1, attempt ke-2, dst (semua attempt ditampilkan)
- Nilai kosong jika siswa belum mengerjakan
- Sorot nilai tertinggi tiap siswa

**Detail per siswa**
- Tap nama siswa → modal atau halaman detail
- Menampilkan semua sesi siswa tersebut dengan rincian jawaban per soal

**Analitik soal**
- Tabel soal yang paling sering dijawab salah
- Kolom: nomor soal, pertanyaan (dipotong), persentase salah, total attempt
- Diurutkan berdasarkan persentase salah tertinggi
- Bisa difilter per paket

**Export CSV**
- Tombol "Export CSV" di bagian atas tabel
- File yang diekspor berisi: nama siswa, nama paket, attempt ke-n, skor, tanggal
- Nama file: `rekap-nilai-[nama-paket]-[tanggal].csv`

---

## 5. Manajemen Siswa

**Rute:** `/tentor/siswa`

### Komponen

**Tabel daftar siswa**
- Kolom: nama, username, mapel, status akun, tanggal bergabung, aktivitas terakhir
- Filter berdasarkan: mapel, status akun

**Tambah siswa baru**
- Tombol "Tambah Siswa" membuka form:
  - Nama lengkap
  - Username (sistem memvalidasi keunikan secara real-time)
  - Password
  - Mapel (IPA atau IPS)
- Setelah berhasil → sistem menampilkan ringkasan akun yang bisa di-copy untuk diberikan ke siswa

**Aksi per siswa**
- **Lihat detail** → halaman profil siswa dengan semua riwayat sesinya
- **Reset password** → form input password baru
- **Nonaktifkan akun** → konfirmasi → set `is_active = false`
- **Aktifkan kembali** → set `is_active = true` untuk akun yang sebelumnya dinonaktifkan

### Halaman Detail Siswa

**Rute:** `/tentor/siswa/[user_id]`

- Informasi akun: nama, username, mapel, status, tanggal bergabung
- Statistik: total sesi, rata-rata nilai, nilai tertinggi
- Tabel semua sesi: nama paket, tanggal, skor, jumlah benar
- Tap baris sesi → lihat detail jawaban per soal pada sesi tersebut

---

## Aturan Umum Sisi Tentor

- Tentor bisa mengakses semua data tanpa batasan mapel
- Tentor tidak bisa mengakses halaman `/siswa/*`
- Semua aksi destruktif (hapus, nonaktifkan) selalu memerlukan konfirmasi
- Perubahan pada paket yang aktif langsung terlihat oleh siswa
