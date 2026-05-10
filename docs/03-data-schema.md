# 03 — Data Schema

Dokumentasi lengkap struktur database platform latihan soal OSN SD. Database menggunakan PostgreSQL via Supabase.

---

## Diagram Relasi

```
users
  └─< sesi (one-to-many)
        └─< jawaban (one-to-many)

paket
  └─< soal (one-to-many)
  └─< sesi (one-to-many)

soal
  └─< jawaban (one-to-many)
```

---

## Tabel: `users`

Menyimpan data semua pengguna — baik siswa maupun tentor. Dibedakan via kolom `role`.

| Kolom | Tipe | Keterangan |
|-------|------|------------|
| `id` | `uuid` | Primary key, auto-generated |
| `name` | `text` | Nama lengkap pengguna |
| `username` | `text` | Username unik untuk login |
| `password_hash` | `text` | Password yang sudah di-hash (ditangani Supabase Auth) |
| `role` | `text` | Nilai: `siswa` atau `tentor` |
| `mapel` | `text` | Nilai: `IPA` atau `IPS`. Hanya relevan untuk `role = siswa` |
| `is_active` | `boolean` | Default `true`. Tentor bisa menonaktifkan akun siswa |
| `created_at` | `timestamp` | Waktu akun dibuat |

**Catatan:**
- Kolom `mapel` untuk tentor dibiarkan `null`
- Username bersifat unik di seluruh tabel

---

## Tabel: `paket`

Menyimpan data paket soal dan try out yang dibuat tentor.

| Kolom | Tipe | Keterangan |
|-------|------|------------|
| `id` | `uuid` | Primary key, auto-generated |
| `title` | `text` | Nama paket, contoh: "Paket IPA — Seri 1" |
| `type` | `text` | Nilai: `paket` (10 soal) atau `tryout` (60 soal) |
| `mapel` | `text` | Nilai: `IPA` atau `IPS` |
| `is_active` | `boolean` | Jika `false`, paket tidak muncul di daftar siswa |
| `created_by` | `uuid` | FK ke `users.id` — tentor yang membuat paket |
| `created_at` | `timestamp` | Waktu paket dibuat |

---

## Tabel: `soal`

Menyimpan semua soal yang terikat langsung ke sebuah paket.

| Kolom | Tipe | Keterangan |
|-------|------|------------|
| `id` | `uuid` | Primary key, auto-generated |
| `paket_id` | `uuid` | FK ke `paket.id` |
| `nomor_urut` | `integer` | Urutan soal dalam paket, dimulai dari 1 |
| `pertanyaan` | `text` | Teks pertanyaan soal |
| `pilihan_a` | `text` | Teks pilihan A |
| `pilihan_b` | `text` | Teks pilihan B |
| `pilihan_c` | `text` | Teks pilihan C |
| `pilihan_d` | `text` | Teks pilihan D |
| `kunci_jawaban` | `text` | Nilai: `A`, `B`, `C`, atau `D` |
| `pembahasan` | `text` | Teks pembahasan jawaban |
| `sub_topik` | `text` | Label sub-topik internal, hanya terlihat oleh tentor |
| `img_soal_url` | `text` | URL gambar untuk pertanyaan. `null` jika tidak ada |
| `img_a_url` | `text` | URL gambar untuk pilihan A. `null` jika tidak ada |
| `img_b_url` | `text` | URL gambar untuk pilihan B. `null` jika tidak ada |
| `img_c_url` | `text` | URL gambar untuk pilihan C. `null` jika tidak ada |
| `img_d_url` | `text` | URL gambar untuk pilihan D. `null` jika tidak ada |
| `img_pembahasan_url` | `text` | URL gambar untuk pembahasan. `null` jika tidak ada |
| `created_at` | `timestamp` | Waktu soal dibuat |

**Catatan:**
- Semua kolom `img_*_url` menyimpan URL dari Supabase Storage, bukan file binary
- Soal tanpa gambar membiarkan kolom `img_*` bernilai `null`
- `nomor_urut` menentukan urutan tampil soal, tidak diacak

---

## Tabel: `sesi`

Menyimpan setiap sesi pengerjaan siswa. Satu baris = satu attempt.

| Kolom | Tipe | Keterangan |
|-------|------|------------|
| `id` | `uuid` | Primary key, auto-generated |
| `user_id` | `uuid` | FK ke `users.id` — siswa yang mengerjakan |
| `paket_id` | `uuid` | FK ke `paket.id` — paket yang dikerjakan |
| `skor` | `integer` | Nilai akhir 0–100. `null` jika belum disubmit |
| `total_benar` | `integer` | Jumlah jawaban benar. `null` jika belum disubmit |
| `status` | `text` | Nilai: `berlangsung` atau `selesai` |
| `mulai_at` | `timestamp` | Waktu sesi dimulai |
| `selesai_at` | `timestamp` | Waktu submit. `null` jika sesi masih berlangsung |

**Catatan:**
- Siswa yang kembali ke paket yang sama akan memiliki beberapa baris `sesi` dengan `paket_id` yang sama
- Sesi dengan `status = berlangsung` adalah sesi yang bisa dilanjutkan
- Jika siswa membuka paket yang sudah punya sesi `berlangsung`, sistem melanjutkan sesi tersebut
- Sistem formula skor: `(total_benar / total_soal) × 100`, dibulatkan ke integer

---

## Tabel: `jawaban`

Menyimpan jawaban siswa per soal per sesi.

| Kolom | Tipe | Keterangan |
|-------|------|------------|
| `id` | `uuid` | Primary key, auto-generated |
| `sesi_id` | `uuid` | FK ke `sesi.id` |
| `soal_id` | `uuid` | FK ke `soal.id` |
| `jawaban_siswa` | `text` | Nilai: `A`, `B`, `C`, `D`. `null` jika belum dijawab |
| `is_benar` | `boolean` | `true` jika `jawaban_siswa = soal.kunci_jawaban`. Dihitung saat submit |
| `answered_at` | `timestamp` | Waktu terakhir jawaban diubah (auto-save) |

**Catatan:**
- Baris `jawaban` dibuat untuk semua soal saat sesi dimulai, dengan `jawaban_siswa = null`
- Setiap kali siswa memilih jawaban, baris diupdate (bukan insert baru) — ini yang membuat auto-save bisa berjalan
- `is_benar` hanya dihitung dan diisi saat siswa submit, bukan saat menjawab

---

## Format Import Soal

### Format JSON

```json
[
  {
    "nomor_urut": 1,
    "pertanyaan": "Proses fotosintesis pada tumbuhan menghasilkan ...",
    "pilihan_a": "Oksigen dan glukosa",
    "pilihan_b": "Karbon dioksida dan air",
    "pilihan_c": "Nitrogen dan protein",
    "pilihan_d": "Hidrogen dan mineral",
    "kunci_jawaban": "A",
    "pembahasan": "Fotosintesis mengubah CO₂ dan H₂O menjadi glukosa dan O₂ dengan bantuan cahaya matahari.",
    "sub_topik": "Biologi - Fotosintesis",
    "ada_gambar_soal": false,
    "ada_gambar_a": false,
    "ada_gambar_b": false,
    "ada_gambar_c": false,
    "ada_gambar_d": false,
    "ada_gambar_pembahasan": false
  }
]
```

### Format CSV

```
nomor_urut,pertanyaan,pilihan_a,pilihan_b,pilihan_c,pilihan_d,kunci_jawaban,pembahasan,sub_topik,ada_gambar_soal,ada_gambar_a,ada_gambar_b,ada_gambar_c,ada_gambar_d,ada_gambar_pembahasan
1,"Proses fotosintesis menghasilkan ...","Oksigen dan glukosa","Karbon dioksida","Nitrogen","Hidrogen",A,"Fotosintesis menghasilkan O₂ dan glukosa","Biologi - Fotosintesis",false,false,false,false,false,false
```

**Aturan import:**
- Kolom `ada_gambar_*` bernilai `true` atau `false`
- Soal dengan `ada_gambar_* = true` akan masuk antrian upload gambar setelah parsing
- Teks yang mengandung koma harus dibungkus tanda kutip pada CSV
- Encoding file harus UTF-8

---

## Struktur Penyimpanan Gambar (Supabase Storage)

```
osn-storage/
  └── soal-images/
        └── {paket_id}/
              └── {soal_id}/
                    ├── soal.jpg
                    ├── pilihan_a.jpg
                    ├── pilihan_b.jpg
                    ├── pilihan_c.jpg
                    ├── pilihan_d.jpg
                    └── pembahasan.jpg
```

- Semua gambar disimpan dalam bucket `soal-images`
- Path menggunakan `paket_id` dan `soal_id` untuk menghindari konflik nama file
- Format gambar yang didukung: `.jpg`, `.jpeg`, `.png`, `.webp`
- Ukuran maksimal per gambar: 5MB
