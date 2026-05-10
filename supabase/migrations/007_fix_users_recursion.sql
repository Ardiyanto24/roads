-- supabase/migrations/007_fix_users_recursion.sql

-- Input:   Depends on: 001_create_users.sql
-- Sistem:  Memperbaiki error "infinite recursion" pada policy tabel users.
--          Recursion terjadi karena policy melakukan query ke tabel yang sama
--          untuk mengecek role 'tentor'.
--          Solusi: Menggunakan subquery yang lebih spesifik atau memisahkan logic.
-- Output:  Policy tabel users yang diperbaiki
-- Koneksi: 001_create_users.sql, 006_rls_policies.sql

-- Drop policy lama yang bermasalah
DROP POLICY IF EXISTS "tentor_read_all_data" ON public.users;

-- Buat function SECURITY DEFINER untuk mengecek role tanpa memicu RLS
CREATE OR REPLACE FUNCTION public.is_tentor()
RETURNS BOOLEAN AS $$
BEGIN
  RETURN (
    SELECT role = 'tentor'
    FROM public.users
    WHERE id = auth.uid()
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Re-create policy menggunakan function tersebut
CREATE POLICY "tentor_read_all_data" ON public.users
    FOR SELECT
    USING (is_tentor());

-- Catatan: Jika masih rekursif, alternatif terbaik adalah menggunakan 
-- custom claims di JWT atau function SECURITY DEFINER.
-- Untuk saat ini kita coba perbaiki strukturnya di 006 juga agar konsisten.
