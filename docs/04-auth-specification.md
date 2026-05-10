# 04 — Auth Specification

Dokumentasi sistem autentikasi platform latihan soal OSN SD. Auth dikelola via Supabase Auth dengan username dan password.

---

## Ringkasan Sistem Auth

- Tidak ada registrasi mandiri — semua akun dibuat oleh tentor
- Login menggunakan username dan password
- Dua role: `siswa` dan `tentor`
- Session berbasis JWT yang dikelola Supabase secara otomatis
- Redirect otomatis berdasarkan role setelah login

---

## Alur Login

```
1. Pengguna membuka aplikasi → diarahkan ke /login
2. Input username dan password
3. Sistem memvalidasi kredensial via Supabase Auth
4. Jika gagal → tampilkan pesan error, tetap di /login
5. Jika berhasil → cek role dari tabel users
   - role = tentor → redirect ke /tentor/dashboard
   - role = siswa  → redirect ke /siswa/dashboard
6. Session JWT disimpan di browser (httpOnly cookie)
```

---

## Role & Hak Akses

### Role: `siswa`

| Akses | Keterangan |
|-------|------------|
| `/siswa/*` | Semua halaman sisi siswa |
| Hanya paket dengan `mapel` sesuai miliknya | Siswa IPA tidak bisa melihat paket IPS |
| Hanya data milik sendiri | Tidak bisa melihat jawaban atau sesi siswa lain |
| Read-only pada data soal | Tidak bisa mengubah atau menghapus soal |

### Role: `tentor`

| Akses | Keterangan |
|-------|------------|
| `/tentor/*` | Semua halaman sisi tentor |
| Semua data paket, soal, siswa, sesi | Full read/write |
| Tidak bisa mengakses `/siswa/*` | Halaman siswa hanya untuk siswa |

---

## Manajemen Akun oleh Tentor

### Membuat akun siswa baru

1. Tentor membuka halaman manajemen siswa
2. Tentor mengisi nama, username, password, dan memilih mapel (IPA/IPS)
3. Sistem membuat akun via Supabase Auth
4. Tentor menyerahkan username dan password kepada siswa secara langsung

### Aturan username

- Hanya huruf kecil, angka, dan underscore
- Minimal 4 karakter, maksimal 20 karakter
- Harus unik di seluruh sistem

### Aturan password

- Minimal 6 karakter
- Tidak ada aturan kompleksitas khusus (siswa SD)
- Tentor bisa reset password siswa kapan saja dari halaman manajemen siswa

### Menonaktifkan akun siswa

- Tentor bisa mengubah `is_active = false` pada akun siswa
- Akun nonaktif tidak bisa login — sistem menampilkan pesan "Akun tidak aktif"
- Data siswa tetap tersimpan, tidak dihapus

---

## Proteksi Rute

Semua rute diproteksi di level middleware Next.js:

| Rute | Akses |
|------|-------|
| `/login` | Publik. Jika sudah login, redirect ke dashboard sesuai role |
| `/siswa/*` | Hanya `role = siswa` dan `is_active = true` |
| `/tentor/*` | Hanya `role = tentor` |
| `/` | Redirect ke `/login` |

---

## Penanganan Sesi

- JWT token berlaku selama 7 hari
- Token diperbarui otomatis oleh Supabase jika masih aktif
- Jika token kedaluwarsa, pengguna diarahkan kembali ke `/login`
- Tombol "Keluar" menghapus session dan mengarahkan ke `/login`

---

## Keamanan

- Password di-hash oleh Supabase Auth (bcrypt), tidak disimpan plain text
- Row Level Security (RLS) diaktifkan di semua tabel Supabase
- Siswa hanya bisa membaca dan menulis data miliknya sendiri via RLS policy
- Tentor memiliki akses penuh via service role key yang hanya digunakan di server-side
- Semua request ke Supabase menggunakan HTTPS

### Contoh RLS Policy — tabel `sesi`

```sql
-- Siswa hanya bisa melihat sesi miliknya sendiri
CREATE POLICY "siswa_read_own_sesi"
ON sesi FOR SELECT
USING (auth.uid() = user_id);

-- Siswa hanya bisa insert sesi untuk dirinya sendiri
CREATE POLICY "siswa_insert_own_sesi"
ON sesi FOR INSERT
WITH CHECK (auth.uid() = user_id);
```
