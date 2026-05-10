-- supabase/migrations/006_rls_policies.sql

-- Input:   Depends on: 001-005 migrations
-- Sistem:  Kompilasi semua Row Level Security (RLS) policy untuk kemudahan audit.
--          File ini memastikan semua kebijakan keamanan diterapkan secara konsisten.
--          Menggunakan DROP POLICY IF EXISTS untuk mencegah konflik saat re-migration.
-- Output:  Kumpulan RLS policies untuk semua tabel utama
-- Koneksi: 001_create_users.sql, 002_create_paket.sql, 003_create_soal.sql,
--          004_create_sesi.sql, 005_create_jawaban.sql

-- ==========================================
-- 1. TABEL: users
-- ==========================================
DROP POLICY IF EXISTS "siswa_read_own_data" ON public.users;
CREATE POLICY "siswa_read_own_data" ON public.users FOR SELECT USING (auth.uid() = id);

DROP POLICY IF EXISTS "siswa_update_own_data" ON public.users;
CREATE POLICY "siswa_update_own_data" ON public.users FOR UPDATE USING (auth.uid() = id);

-- Policy "tentor_read_all_data" sengaja tidak dibuat di sini karena butuh
-- function is_tentor() SECURITY DEFINER. Lihat 007_fix_users_recursion.sql.

-- ==========================================
-- 2. TABEL: paket
-- ==========================================
DROP POLICY IF EXISTS "authenticated_select_paket" ON public.paket;
CREATE POLICY "authenticated_select_paket" ON public.paket FOR SELECT TO authenticated USING (true);

-- ==========================================
-- 3. TABEL: soal
-- ==========================================
DROP POLICY IF EXISTS "authenticated_select_soal" ON public.soal;
CREATE POLICY "authenticated_select_soal" ON public.soal FOR SELECT TO authenticated USING (true);

-- ==========================================
-- 4. TABEL: sesi
-- ==========================================
DROP POLICY IF EXISTS "siswa_select_own_sesi" ON public.sesi;
CREATE POLICY "siswa_select_own_sesi" ON public.sesi FOR SELECT USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "siswa_insert_own_sesi" ON public.sesi;
CREATE POLICY "siswa_insert_own_sesi" ON public.sesi FOR INSERT WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "siswa_update_own_sesi" ON public.sesi;
CREATE POLICY "siswa_update_own_sesi" ON public.sesi FOR UPDATE USING (auth.uid() = user_id);

-- ==========================================
-- 5. TABEL: jawaban
-- ==========================================
DROP POLICY IF EXISTS "siswa_manage_own_jawaban" ON public.jawaban;
CREATE POLICY "siswa_manage_own_jawaban" ON public.jawaban FOR ALL USING (
    EXISTS (SELECT 1 FROM public.sesi WHERE id = sesi_id AND user_id = auth.uid())
);
