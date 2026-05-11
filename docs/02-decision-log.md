# 02 — Decision Log

Dokumen ini mencatat semua keputusan penting yang dibuat selama sesi perancangan platform latihan soal OSN SD. Setiap keputusan disertai konteks dan alasan agar bisa dijadikan rujukan saat development.

---

## Produk & Skala

| # | Keputusan | Alasan |
|---|-----------|--------|
| D-01 | Jumlah siswa awal < 20 orang | Skala kecil, cukup dengan Supabase free tier |
| D-02 | Platform dipakai jangka panjang lintas musim OSN | Desain database dan fitur dibuat extensible sejak awal |
| D-03 | Mata pelajaran: IPA dan IPS SD | Sesuai fokus tentor saat ini |

---

## Jenis Soal & Konten

| # | Keputusan | Alasan |
|---|-----------|--------|
| D-04 | Hanya soal Pilihan Ganda untuk saat ini | Essay ditunda karena memerlukan sistem koreksi manual yang kompleks |
| D-05 | Soal mendukung gambar di pertanyaan, pilihan jawaban (A–D), dan pembahasan | Soal OSN SD sering menggunakan gambar dan tabel sebagai konteks |
| D-06 | Soal mendukung tabel dalam konten | Tabel sering muncul di soal IPA dan IPS |
| D-07 | Gambar disimpan sebagai URL di database, file fisik di Supabase Storage | Pemisahan data dan aset, memudahkan CDN dan backup |

---

## Jenis Latihan

| # | Keputusan | Alasan |
|---|-----------|--------|
| D-08 | Dua jenis latihan: Paket (10 soal) dan Try Out (60 soal) | Sesuai kebutuhan tentor untuk sesi latihan harian dan simulasi penuh |
| D-09 | Tidak ada latihan bebas per topik untuk saat ini | Menyederhanakan alur siswa dan kontrol konten oleh tentor |
| D-10 | Urutan soal tetap, tidak diacak | Tentor merancang urutan soal secara strategis |
| D-11 | Opsi jawaban tidak diacak | Konsisten dengan D-10, menyederhanakan sistem penyimpanan kunci jawaban |

---

## Alur Pengerjaan Soal

| # | Keputusan | Alasan |
|---|-----------|--------|
| D-12 | Navigasi soal bebas — siswa bisa maju dan mundur kapan saja | Fleksibilitas pengerjaan, sesuai standar ujian pada umumnya |
| D-13 | Jawaban auto-save setiap kali siswa memilih jawaban | Menghindari kehilangan progres jika browser ditutup tanpa sengaja |
| D-14 | Sesi bisa dilanjutkan jika browser ditutup sebelum submit | Jawaban tersimpan otomatis di database, sesi dideteksi saat login kembali |
| D-15 | Alur: jawab semua soal → submit → lihat nilai → lihat pembahasan | Linear dan jelas, pembahasan hanya muncul setelah submit |
| D-16 | Konfirmasi muncul jika ada soal yang belum dijawab saat submit | Mengurangi kesalahan submit terlalu cepat |
| D-17 | Siswa bisa mengerjakan paket yang sama berkali-kali | Mendukung latihan berulang untuk peningkatan nilai |
| D-18 | Setelah melihat pembahasan, siswa harus kembali ke dashboard dulu sebelum mengerjakan ulang | Memberikan jeda refleksi antar sesi |

---

## Sistem Nilai & Progres

| # | Keputusan | Alasan |
|---|-----------|--------|
| D-19 | Semua nilai dari semua attempt disimpan (bukan hanya nilai terakhir atau tertinggi) | Tentor bisa melihat perkembangan siswa dari waktu ke waktu |
| D-20 | Nilai yang ditampilkan di dashboard siswa adalah nilai terakhir | Paling relevan untuk siswa, nilai lain tetap tersedia di riwayat |

---

## Manajemen Soal oleh Tentor

| # | Keputusan | Alasan |
|---|-----------|--------|
| D-21 | Soal diinput langsung ke paket, tidak melalui bank soal terpisah | Menyederhanakan alur tentor, soal terikat ke paket sejak awal |
| D-22 | Input soal mendukung dua format: JSON dan CSV | JSON untuk yang terbiasa teknis, CSV untuk yang lebih nyaman dengan spreadsheet |
| D-23 | Setelah upload, tentor mereview hasil parsing dan mengupload gambar per soal | Memisahkan pekerjaan berat (input teks massal) dari pekerjaan detail (gambar) |
| D-24 | Sub-topik soal hanya terlihat oleh tentor, tidak ditampilkan ke siswa | Sub-topik untuk keperluan analitik internal, bukan informasi yang relevan untuk siswa |

---

## Akses & Autentikasi

| # | Keputusan | Alasan |
|---|-----------|--------|
| D-25 | Siswa login dengan username dan password yang ditetapkan oleh tentor | Kontrol akses penuh di tangan tentor, siswa tidak perlu mendaftar sendiri |
| D-26 | Satu akun siswa terikat ke satu mapel (IPA atau IPS) | Siswa langsung diarahkan ke konten yang relevan tanpa perlu memilih |
| D-27 | Setelah login, siswa langsung diarahkan ke dashboard sesuai mapelnya | Menyederhanakan alur masuk, tidak ada halaman pemilihan mapel |
| D-28 | Satu tabel `users` untuk siswa dan tentor, dibedakan via kolom `role` | Menyederhanakan sistem autentikasi, logic yang sama untuk semua pengguna |

---

| # | Keputusan | Alasan |
|---|-----------|--------|
| D-29 | Export rekap nilai dalam format CSV | Cukup untuk kebutuhan saat ini, mudah dibuka di Excel/Sheets |
| D-30 | Analitik soal paling sering salah tersedia di dashboard tentor | Membantu tentor mengidentifikasi topik yang perlu penguatan |

---

## Tech Stack

| # | Keputusan | Alasan |
|---|-----------|--------|
| D-31 | Frontend: Next.js | SSR untuk performa, routing yang matang, ekosistem React |
| D-32 | Backend & Database: Supabase (PostgreSQL) | Auth, database, storage, dan API dalam satu platform, free tier cukup untuk skala awal |
| D-33 | Hosting: Vercel | Integrasi native dengan Next.js, free tier tersedia |
| D-34 | Styling: Tailwind CSS | Utility-first, cepat untuk development, konsisten dengan desain system |

---

## Database & Migration

| # | Keputusan | Alasan |
|---|-----------|--------|
| D-35 | Inisialisasi Supabase via project console, bukan Supabase CLI | Lebih cepat dan visual; CLI tidak terinstall di environment lokal |
| D-36 | Migration SQL ditulis manual per tabel, bukan auto-generate | Kontrol penuh atas struktur, index, dan RLS policies dalam satu file |
| D-37 | Ekstensi `uuid-ossp` untuk generate UUID | Standard Supabase/PostgreSQL, kompatibel dengan `auth.users.id` |
| D-38 | Policy RLS tentor yang query `public.users` secara rekursif diperbaiki dengan function `SECURITY DEFINER` | Query ke tabel yang sama dari dalam RLS policy menyebabkan infinite recursion error |
| D-39 | Function `is_tentor()` dibuat `SECURITY DEFINER` agar bisa query `public.users` tanpa memicu RLS | Satu-satunya cara reliabel untuk mengecek role di RLS policy tanpa recursion; function terpisah dari policy agar mudah di-audit |
| D-40 | Migration 006 tidak membuat ulang policy `tentor_read_all_data` — diserahkan ke migration 007 | Migration 007 yang mendefinisikan function `is_tentor()`, sehingga 006 tidak bisa mereferensinya tanpa error urutan eksekusi |
| D-41 | UNIQUE index pada `jawaban(sesi_id, soal_id)` untuk mencegah duplikasi baris | Auto-save meng-update baris yang sama (bukan insert baru); tanpa constraint, refresh atau network retry bisa membuat duplikat |
| D-42 | Policy `tentor_read_all_data` dihapus dari migration 001 | Policy tersebut menyebabkan recursive query ke `public.users` saat pertama kali dibuat — meski di-drop oleh 007, ada window singkat di mana policy bermasalah itu aktif dan berpotensi menyebabkan error saat migration 001 dieksekusi |