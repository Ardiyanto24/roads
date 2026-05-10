-- supabase/migrations/001_create_users.sql

-- Input:   None
-- Sistem:  Membuat ekstensi uuid-ossp dan tabel users untuk profil pengguna.
--          Tabel ini berelasi 1:1 dengan auth.users milik Supabase.
--          Siswa hanya bisa melihat dan mengupdate data mereka sendiri.
-- Output:  Tabel users, index username & role, RLS enabled + policy
-- Koneksi: docs/03-data-schema.md, docs/04-auth-specification.md, 006_rls_policies.sql

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TABLE IF NOT EXISTS public.users (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    username TEXT NOT NULL UNIQUE,
    password_hash TEXT, -- Untuk referensi/sinkronisasi jika diperlukan
    role TEXT NOT NULL CHECK (role IN ('siswa', 'tentor')),
    mapel TEXT CHECK (mapel IN ('IPA', 'IPS')),
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexing
CREATE INDEX idx_users_username ON public.users(username);
CREATE INDEX idx_users_role ON public.users(role);

-- RLS
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;

-- Policy: Siswa hanya bisa melihat data sendiri
CREATE POLICY "siswa_read_own_data" ON public.users
    FOR SELECT
    USING (auth.uid() = id);

-- Policy: Siswa hanya bisa update data sendiri (terbatas pada kolom tertentu biasanya, tapi di sini diizinkan umum)
CREATE POLICY "siswa_update_own_data" ON public.users
    FOR UPDATE
    USING (auth.uid() = id);

-- Policy: Tentor bisa melihat semua data (Opsional berdasarkan docs 04)
CREATE POLICY "tentor_read_all_data" ON public.users
    FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM public.users
            WHERE id = auth.uid() AND role = 'tentor'
        )
    );
