-- supabase/migrations/008_v2_fixes.sql

-- Input:   Depends on: 001-007 migrations (v1, already executed)
-- Sistem:  Mengaplikasikan delta perubahan v2 ke database yang sudah running v1.
--          1. Hapus policy rekursif sisa dari 001
--          2. Tambah UNIQUE index pada jawaban(sesi_id, soal_id)
-- Output:  UNIQUE constraint pada jawaban, policy users dipastikan bersih
-- Koneksi: 001_create_users.sql, 005_create_jawaban.sql, 007_fix_users_recursion.sql

-- ==========================================
-- 1. Cleanup policy users (delta dari 001 v2)
-- ==========================================
DROP POLICY IF EXISTS "tentor_read_all_data" ON public.users;
CREATE POLICY "tentor_read_all_data" ON public.users
    FOR SELECT
    USING (public.is_tentor());

-- ==========================================
-- 2. Unique index jawaban (delta dari 005 v2)
-- ==========================================
CREATE UNIQUE INDEX IF NOT EXISTS idx_jawaban_sesi_soal
    ON public.jawaban(sesi_id, soal_id);