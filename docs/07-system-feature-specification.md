# 07 — System Feature Specification

Dokumentasi fitur-fitur sistem yang bersifat lintas sisi — berlaku untuk siswa maupun tentor, atau berjalan di background tanpa interaksi langsung dari pengguna.

---

## 1. Auto-save Jawaban

### Cara Kerja

Setiap kali siswa memilih jawaban pada sebuah soal, sistem langsung menyimpan pilihan tersebut ke database tanpa perlu interaksi tambahan dari siswa.

**Alur teknis:**
1. Siswa tap pilihan jawaban
2. UI langsung menampilkan pilihan sebagai terpilih (optimistic update)
3. Request PATCH dikirim ke Supabase untuk mengupdate `jawaban.jawaban_siswa`
4. Jika request gagal (koneksi terputus), sistem menyimpan perubahan ke antrian lokal
5. Antrian diproses ulang saat koneksi kembali

### Ketahanan Sesi

- Sesi yang belum disubmit (`status = berlangsung`) tetap tersimpan di database
- Jika siswa menutup browser dan membuka kembali, sistem mendeteksi sesi yang masih berlangsung
- Semua jawaban yang sudah tersimpan dimuat kembali secara otomatis
- Siswa melanjutkan dari posisi terakhir tanpa kehilangan progres

---

## 2. Sistem Penilaian

### Cara Kerja

Penilaian dilakukan secara otomatis saat siswa menekan tombol submit.

**Alur teknis:**
1. Siswa submit → sistem mengambil semua baris `jawaban` untuk sesi tersebut
2. Setiap `jawaban_siswa` dibandingkan dengan `soal.kunci_jawaban`
3. Kolom `is_benar` diupdate untuk setiap baris `jawaban`
4. `total_benar` dihitung dari jumlah baris dengan `is_benar = true`
5. `skor` dihitung: `round((total_benar / total_soal) × 100)`
6. Kolom `sesi.skor`, `sesi.total_benar`, `sesi.status`, dan `sesi.selesai_at` diupdate sekaligus
7. Siswa diredirect ke halaman hasil

### Aturan Penilaian

- Soal yang tidak dijawab (`jawaban_siswa = null`) dihitung sebagai salah
- Tidak ada pengurangan nilai untuk jawaban salah
- Skor selalu berupa bilangan bulat (0–100)
- Formula: `skor = round((total_benar / total_soal) × 100)`

---

## 3. Proteksi Rute & Middleware

Semua rute diproteksi di level middleware Next.js sebelum halaman dirender.

| Kondisi | Tindakan |
|---------|----------|
| Tidak ada session | Redirect ke `/login` |
| Session valid, role `siswa`, akses `/tentor/*` | Redirect ke `/siswa/dashboard` |
| Session valid, role `tentor`, akses `/siswa/*` | Redirect ke `/tentor/dashboard` |
| Session valid, `is_active = false` | Redirect ke `/login` dengan pesan "Akun tidak aktif" |
| Session kedaluwarsa | Redirect ke `/login` |

---

## 4. Responsif & Mobile-first

Karena siswa menggunakan HP, seluruh sisi siswa dirancang dengan pendekatan mobile-first.

### Breakpoint

| Nama | Lebar | Target perangkat |
|------|-------|-----------------|
| Mobile | < 640px | HP siswa |
| Tablet | 640px – 1024px | Tablet |
| Desktop | > 1024px | Laptop tentor |

### Penyesuaian per Breakpoint

**Sisi siswa (mobile-first):**
- Pilihan jawaban ditampilkan secara vertikal, satu kolom penuh
- Navigasi soal menggunakan scroll horizontal
- Gambar soal bisa di-zoom dengan pinch gesture
- Font minimal 15px untuk kenyamanan membaca

**Sisi tentor (desktop-first):**
- Tabel dengan banyak kolom menggunakan scroll horizontal pada layar kecil
- Sidebar navigasi menjadi bottom navigation pada mobile
- Form upload soal tetap bisa digunakan di tablet

---

## 5. Penanganan Gambar

### Upload

- Gambar diupload dari browser ke Supabase Storage via signed URL
- Validasi di client: format file dan ukuran (maks 5MB)
- Progress bar ditampilkan selama upload berlangsung
- Setelah upload berhasil, URL gambar disimpan ke kolom `img_*_url` di tabel `soal`

### Tampilan

- Gambar dioptimalkan via Next.js Image component (lazy loading, format modern)
- Siswa bisa tap gambar untuk memperbesar (lightbox sederhana)
- Jika gambar gagal dimuat, placeholder kosong ditampilkan tanpa error yang mengganggu

---

## 6. Parsing File Import Soal

### JSON

- File diparse sebagai JSON array
- Setiap objek dalam array divalidasi terhadap skema yang ditentukan
- Error dilaporkan per objek: "Soal nomor 5: kolom `kunci_jawaban` tidak valid"

### CSV

- File diparse baris per baris menggunakan library papaparse
- Header baris pertama dicocokkan dengan nama kolom yang diharapkan
- Nilai boolean (`true`/`false`) pada kolom `ada_gambar_*` diparse case-insensitive
- Tanda kutip ganda digunakan untuk teks yang mengandung koma

### Validasi Bersama

| Aturan | Pesan error |
|--------|-------------|
| Kolom wajib kosong | "Soal [N]: kolom [nama_kolom] tidak boleh kosong" |
| `kunci_jawaban` bukan A/B/C/D | "Soal [N]: kunci jawaban harus A, B, C, atau D" |
| Jumlah soal tidak sesuai tipe | "Jumlah soal ([N]) tidak sesuai tipe paket ([10/60])" |
| `nomor_urut` duplikat | "Nomor urut [N] muncul lebih dari sekali" |
| Format file tidak dikenal | "Format file tidak didukung. Gunakan .json atau .csv" |

---

## 7. Export CSV Rekap Nilai

### Format File

```
nama_siswa,username,mapel,nama_paket,tipe,attempt,skor,total_benar,total_soal,tanggal
Budi Santoso,budi01,IPA,Paket IPA Seri 1,paket,1,80,8,10,2025-05-01
Budi Santoso,budi01,IPA,Paket IPA Seri 1,paket,2,90,9,10,2025-05-03
```

### Aturan

- Encoding: UTF-8 dengan BOM agar terbuka dengan benar di Excel
- Semua attempt ditampilkan, bukan hanya nilai terakhir
- Diurutkan berdasarkan nama siswa, lalu tanggal ascending
- Nama file: `rekap-nilai-[slug-nama-paket]-[YYYY-MM-DD].csv`

---

## 8. Keamanan Data

- Row Level Security (RLS) diaktifkan di semua tabel
- Siswa hanya bisa read/write data miliknya sendiri
- Tentor menggunakan server-side Supabase client dengan service role untuk operasi admin
- Tidak ada data sensitif yang dikirim ke client selain yang diperlukan untuk tampilan
- Kunci jawaban tidak dikirim ke browser siswa selama sesi pengerjaan berlangsung — hanya dikirim setelah submit
