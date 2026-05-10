-- supabase/migrations/005_create_jawaban.sql

-- Input:   Depends on: 004_create_sesi.sql, 003_create_soal.sql
-- Sistem:  Membuat tabel jawaban siswa per soal per sesi.
--          Mendukung auto-save melalui operasi UPDATE pada jawaban_siswa.
--          Akses dibatasi pada siswa pemilik sesi.
-- Output:  Tabel jawaban, index sesi_id/soal_id, RLS enabled + policy
-- Koneksi: 004_create_sesi.sql, 003_create_soal.sql, 006_rls_policies.sql

CREATE TABLE IF NOT EXISTS public.jawaban (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    sesi_id UUID NOT NULL REFERENCES public.sesi(id) ON DELETE CASCADE,
    soal_id UUID NOT NULL REFERENCES public.soal(id) ON DELETE CASCADE,
    jawaban_siswa TEXT CHECK (jawaban_siswa IN ('A', 'B', 'C', 'D')),
    is_benar BOOLEAN,
    answered_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexing
CREATE INDEX idx_jawaban_sesi_id ON public.jawaban(sesi_id);
CREATE INDEX idx_jawaban_soal_id ON public.jawaban(soal_id);

-- Mencegah duplikasi: satu sesi hanya boleh punya satu baris jawaban per soal
CREATE UNIQUE INDEX idx_jawaban_sesi_soal ON public.jawaban(sesi_id, soal_id);

-- RLS
ALTER TABLE public.jawaban ENABLE ROW LEVEL SECURITY;

-- Policy: Siswa hanya bisa SELECT/UPDATE jawaban milik sesinya sendiri
CREATE POLICY "siswa_manage_own_jawaban" ON public.jawaban
    FOR ALL
    USING (
        EXISTS (
            SELECT 1 FROM public.sesi
            WHERE id = sesi_id AND user_id = auth.uid()
        )
    );
