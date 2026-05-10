-- supabase/migrations/004_create_sesi.sql

-- Input:   Depends on: 001_create_users.sql, 002_create_paket.sql
-- Sistem:  Membuat tabel sesi untuk menyimpan attempt pengerjaan siswa.
--          Status 'berlangsung' memungkinkan pengerjaan dilanjutkan.
--          Siswa hanya bisa mengakses sesi miliknya sendiri.
-- Output:  Tabel sesi, index user_id/paket_id/status, RLS enabled + policy
-- Koneksi: 001_create_users.sql, 002_create_paket.sql, 006_rls_policies.sql

CREATE TABLE IF NOT EXISTS public.sesi (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    paket_id UUID NOT NULL REFERENCES public.paket(id) ON DELETE CASCADE,
    skor INTEGER,
    total_benar INTEGER,
    status TEXT NOT NULL CHECK (status IN ('berlangsung', 'selesai')) DEFAULT 'berlangsung',
    mulai_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    selesai_at TIMESTAMP WITH TIME ZONE
);

-- Indexing
CREATE INDEX idx_sesi_user_id ON public.sesi(user_id);
CREATE INDEX idx_sesi_paket_id ON public.sesi(paket_id);
CREATE INDEX idx_sesi_status ON public.sesi(status);

-- RLS
ALTER TABLE public.sesi ENABLE ROW LEVEL SECURITY;

-- Policy: Siswa hanya bisa SELECT/INSERT sesi miliknya
CREATE POLICY "siswa_select_own_sesi" ON public.sesi
    FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "siswa_insert_own_sesi" ON public.sesi
    FOR INSERT
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "siswa_update_own_sesi" ON public.sesi
    FOR UPDATE
    USING (auth.uid() = user_id);
