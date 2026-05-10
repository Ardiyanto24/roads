-- supabase/migrations/003_create_soal.sql

-- Input:   Depends on: 002_create_paket.sql
-- Sistem:  Membuat tabel soal yang terikat pada paket.
--          Menyimpan teks pertanyaan, pilihan, kunci, dan URL gambar.
--          Authenticated user bisa membaca soal untuk pengerjaan.
-- Output:  Tabel soal, index paket_id & nomor_urut, RLS enabled + policy
-- Koneksi: 002_create_paket.sql, 006_rls_policies.sql

CREATE TABLE IF NOT EXISTS public.soal (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    paket_id UUID NOT NULL REFERENCES public.paket(id) ON DELETE CASCADE,
    nomor_urut INTEGER NOT NULL,
    pertanyaan TEXT NOT NULL,
    pilihan_a TEXT NOT NULL,
    pilihan_b TEXT NOT NULL,
    pilihan_c TEXT NOT NULL,
    pilihan_d TEXT NOT NULL,
    kunci_jawaban TEXT NOT NULL CHECK (kunci_jawaban IN ('A', 'B', 'C', 'D')),
    pembahasan TEXT,
    sub_topik TEXT,
    img_soal_url TEXT,
    img_a_url TEXT,
    img_b_url TEXT,
    img_c_url TEXT,
    img_d_url TEXT,
    img_pembahasan_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexing
CREATE INDEX idx_soal_paket_id ON public.soal(paket_id);
CREATE INDEX idx_soal_nomor_urut ON public.soal(nomor_urut);

-- RLS
ALTER TABLE public.soal ENABLE ROW LEVEL SECURITY;

-- Policy: Authenticated user bisa SELECT
CREATE POLICY "authenticated_select_soal" ON public.soal
    FOR SELECT
    TO authenticated
    USING (true);

-- Modifikasi hanya via service_role
