# AKUN TEST — Roads Platform

Dua akun untuk menguji middleware proteksi rute.

---

## Akun 1: Tentor

| Field | Value |
|-------|-------|
| Username | `tentor.utama` |
| Password | `tentor123` |
| Nama | Tentor Utama |
| Role | `tentor` |
| Akses | `/tentor/*` |

## Akun 2: Siswa

| Field | Value |
|-------|-------|
| Username | `siswa.uji` |
| Password | `siswa123` |
| Nama | Siswa Uji Coba |
| Role | `siswa` |
| Mapel | `IPA` |
| Akses | `/siswa/*` |

---

## Setup

Jalankan SQL berikut di Supabase Dashboard > SQL Editor.

SQL ini membuat dua user di `auth.users` (dengan UUID sama) dan memasukkan profilnya ke `public.users`.

```sql
-- ============================================================
-- AKUN TEST: Tentor & Siswa
-- Jalankan di Supabase Dashboard > SQL Editor
-- ============================================================

DO $$
DECLARE
  _tentor_id UUID := gen_random_uuid();
  _siswa_id  UUID := gen_random_uuid();
BEGIN

  -- ========== TENTOR ==========

  INSERT INTO auth.users (
    id, instance_id, aud, role,
    email, encrypted_password, email_confirmed_at,
    confirmation_sent_at, confirmed_at,
    raw_app_meta_data, raw_user_meta_data,
    created_at, updated_at
  ) VALUES (
    _tentor_id,
    '00000000-0000-0000-0000-000000000000',
    'authenticated', 'authenticated',
    'tentor.utama@roads.test',
    crypt('tentor123', gen_salt('bf')),
    now(), now(), now(),
    '{"provider":"email","providers":["email"]}',
    '{"username":"tentor.utama"}',
    now(), now()
  );

  INSERT INTO public.users (id, name, username, password_hash, role, mapel, is_active, created_at)
  VALUES (_tentor_id, 'Tentor Utama', 'tentor.utama', NULL, 'tentor', NULL, true, now());

  -- ========== SISWA ==========

  INSERT INTO auth.users (
    id, instance_id, aud, role,
    email, encrypted_password, email_confirmed_at,
    confirmation_sent_at, confirmed_at,
    raw_app_meta_data, raw_user_meta_data,
    created_at, updated_at
  ) VALUES (
    _siswa_id,
    '00000000-0000-0000-0000-000000000000',
    'authenticated', 'authenticated',
    'siswa.uji@roads.test',
    crypt('siswa123', gen_salt('bf')),
    now(), now(), now(),
    '{"provider":"email","providers":["email"]}',
    '{"username":"siswa.uji"}',
    now(), now()
  );

  INSERT INTO public.users (id, name, username, password_hash, role, mapel, is_active, created_at)
  VALUES (_siswa_id, 'Siswa Uji Coba', 'siswa.uji', NULL, 'siswa', 'IPA', true, now());

END $$;
```

> **Catatan:** Jika kamu menggunakan metode login email (bukan username), gunakan `tentor.utama@roads.test` / `tentor123` dan `siswa.uji@roads.test` / `siswa123` untuk login.

---

## Cara Uji Middleware

1. Jalankan `npm run dev`
2. Buka `http://localhost:3000` → harus redirect ke `/login`
3. Login sebagai `tentor.utama` / `tentor123` → redirect ke `/tentor/dashboard`
4. Coba akses `/siswa/dashboard` → harus redirect ke `/tentor/dashboard`
5. Logout, login sebagai `siswa.uji` / `siswa123` → redirect ke `/siswa/dashboard`
6. Coba akses `/tentor/dashboard` → harus redirect ke `/siswa/dashboard`
7. Coba akses `/login` saat sudah login → redirect ke dashboard masing-masing