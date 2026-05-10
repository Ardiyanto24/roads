# 05 — Student Feature Specification

Dokumentasi lengkap fitur-fitur pada sisi siswa platform latihan soal OSN SD.

---

## 1. Dashboard Siswa

**Rute:** `/siswa/dashboard`

### Komponen

**Sapaan personal**
- Menampilkan "Halo, [Nama Siswa]!" di bagian atas halaman
- Badge mapel (IPA atau IPS) di samping nama

**Kartu ringkasan progres**
- Total sesi yang pernah diselesaikan
- Rata-rata nilai dari semua sesi selesai
- Jumlah paket yang tersedia

**Daftar paket aktif**
- Menampilkan semua paket dengan `is_active = true` dan `mapel` sesuai siswa
- Setiap kartu paket menampilkan: nama paket, tipe (Paket/Try Out), jumlah soal, nilai terakhir (jika pernah dikerjakan)
- Status: "Belum dikerjakan", "Sedang dikerjakan", atau nilai terakhir
- Tap kartu → masuk ke detail paket

**Riwayat pengerjaan terbaru**
- 5 sesi terakhir yang diselesaikan
- Menampilkan: nama paket, tanggal, skor

---

## 2. Daftar Paket

**Rute:** `/siswa/paket`

### Komponen

- Daftar semua paket aktif sesuai mapel siswa
- Filter berdasarkan tipe: Semua / Paket / Try Out
- Setiap kartu menampilkan status pengerjaan:
  - **Belum dikerjakan** — tombol "Mulai"
  - **Sedang dikerjakan** — tombol "Lanjutkan" (ada sesi `berlangsung`)
  - **Sudah selesai** — nilai terakhir + tombol "Kerjakan lagi"

---

## 3. Halaman Pengerjaan Soal

**Rute:** `/siswa/paket/[paket_id]/kerjakan`

### Inisiasi Sesi

Saat siswa membuka halaman pengerjaan:
1. Sistem cek apakah ada sesi `berlangsung` untuk paket ini oleh siswa ini
2. Jika ada → lanjutkan sesi tersebut, muat jawaban yang sudah tersimpan
3. Jika tidak ada → buat sesi baru, buat baris `jawaban` untuk semua soal dengan `jawaban_siswa = null`
4. Soal pertama ditampilkan secara default

### Komponen

**Header soal**
- Nomor soal aktif dari total soal (contoh: "Soal 3 dari 10")
- Nama paket

**Konten soal**
- Teks pertanyaan dengan font yang mudah dibaca
- Gambar soal (jika `img_soal_url` tidak null) — bisa di-zoom pada mobile
- Tabel (jika ada dalam konten soal, dirender dari teks)

**Pilihan jawaban**
- Empat pilihan A, B, C, D ditampilkan sebagai tombol besar (mobile-friendly)
- Jika pilihan memiliki gambar (`img_*_url` tidak null), gambar ditampilkan di dalam tombol
- Pilihan yang dipilih diberi highlight warna biru
- Hanya satu pilihan bisa aktif dalam satu waktu

**Auto-save**
- Setiap kali siswa memilih jawaban, `jawaban_siswa` langsung diupdate ke database
- Tidak ada indikator loading yang mengganggu — update berjalan di background
- Jika koneksi terputus, sistem retry otomatis saat koneksi kembali

**Navigasi soal**
- Panel nomor soal di bagian bawah (scrollable secara horizontal untuk Try Out 60 soal)
- Setiap nomor menampilkan status:
  - **Abu-abu** → belum dijawab
  - **Biru** → sudah dijawab
  - **Biru tebal** → soal aktif saat ini
- Tap nomor berapa saja → langsung loncat ke soal tersebut
- Tombol "Sebelumnya" dan "Selanjutnya" untuk navigasi satu per satu

**Tombol Submit**
- Selalu terlihat di bagian bawah halaman
- Jika ada soal yang belum dijawab → tampilkan dialog konfirmasi: "Masih ada [N] soal yang belum dijawab. Tetap submit?"
- Jika semua soal sudah dijawab → konfirmasi langsung: "Submit jawaban sekarang?"
- Setelah konfirmasi → hitung skor, update status sesi ke `selesai`, redirect ke halaman hasil

---

## 4. Halaman Hasil

**Rute:** `/siswa/paket/[paket_id]/hasil/[sesi_id]`

### Komponen

- Skor besar di tengah halaman (0–100)
- Jumlah jawaban benar dan salah
- Persentase nilai
- Nama paket dan tanggal pengerjaan
- Tombol **"Lihat Pembahasan"** → menuju halaman pembahasan
- Tombol **"Kembali ke Dashboard"** → menuju dashboard

### Aturan

- Halaman ini hanya bisa diakses setelah sesi berstatus `selesai`
- Siswa tidak bisa kembali ke halaman pengerjaan dari sini

---

## 5. Halaman Pembahasan

**Rute:** `/siswa/paket/[paket_id]/pembahasan/[sesi_id]`

### Komponen

**Daftar soal dengan hasil**
- Semua soal ditampilkan berurutan
- Setiap soal menampilkan:
  - Teks dan gambar pertanyaan
  - Pilihan jawaban siswa (ditandai warna merah jika salah)
  - Kunci jawaban yang benar (ditandai warna hijau)
  - Teks pembahasan
  - Gambar pembahasan (jika ada)

**Navigasi**
- Panel nomor soal sama seperti saat pengerjaan
- Setiap nomor menampilkan status: hijau (benar) atau merah (salah)

**Tombol Kembali ke Dashboard**
- Di bagian akhir halaman dan di header
- Mengarahkan ke `/siswa/dashboard`

### Aturan

- Halaman ini hanya bisa diakses setelah sesi berstatus `selesai`
- Siswa tidak bisa mengubah jawaban dari halaman ini

---

## 6. Riwayat & Progres Pribadi

**Rute:** `/siswa/riwayat`

### Komponen

**Grafik nilai**
- Line chart nilai dari waktu ke waktu
- Sumbu X: tanggal sesi
- Sumbu Y: nilai (0–100)
- Bisa difilter per paket

**Tabel riwayat sesi**
- Semua sesi yang pernah diselesaikan
- Kolom: nama paket, tipe, tanggal, skor, jumlah benar
- Tap baris → melihat kembali halaman pembahasan sesi tersebut
- Filter: semua / paket / try out

---

## Aturan Umum Sisi Siswa

- Siswa hanya bisa melihat paket yang `mapel`-nya sesuai dengan akunnya
- Siswa tidak bisa melihat data siswa lain
- Siswa tidak bisa mengakses rute `/tentor/*`
- Sub-topik soal tidak pernah ditampilkan kepada siswa
