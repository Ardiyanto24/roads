-- supabase/migrations/002_create_paket.sql

-- Input:   Depends on: 001_create_users.sql
-- Sistem:  Membuat tabel paket untuk menyimpan data paket soal dan try out.
--          Paket dibedakan berdasarkan mapel (IPA/IPS) dan tipe.
--          Semua user terotentikasi bisa membaca paket yang aktif.
-- Output:  Tabel paket, index mapel/is_active/created_by, RLS enabled + policy
-- Koneksi: 001_create_users.sql, 006_rls_policies.sql

CREATE TABLE IF NOT EXISTS public.paket (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title TEXT NOT NULL,
    type TEXT NOT NULL CHECK (type IN ('paket', 'tryout')),
    mapel TEXT NOT NULL CHECK (mapel IN ('IPA', 'IPS')),
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_by UUID NOT NULL REFERENCES public.users(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexing
CREATE INDEX idx_paket_mapel ON public.paket(mapel);
CREATE INDEX idx_paket_is_active ON public.paket(is_active);
CREATE INDEX idx_paket_created_by ON public.paket(created_by);

-- RLS
ALTER TABLE public.paket ENABLE ROW LEVEL SECURITY;

-- Policy: Semua user terotentikasi bisa SELECT
CREATE POLICY "authenticated_select_paket" ON public.paket
    FOR SELECT
    TO authenticated
    USING (true);

-- Modifikasi (INSERT/UPDATE/DELETE) hanya via service_role (tidak ada policy publik)
