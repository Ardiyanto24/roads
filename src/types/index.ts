// src/types/index.ts

// Input:   -
// Sistem:  Mendefinisikan semua TypeScript types dan union types untuk platform,
//          sesuai skema database di docs/03-data-schema.md.
// Output:  Type definitions — User, Paket, Soal, Sesi, Jawaban, SoalImport,
//          dan union types Role, Mapel, TipePaket, StatusSesi, PilihanJawaban
// Koneksi: Semua file di project yang membutuhkan type definitions

export type Role = 'siswa' | 'tentor'

export type Mapel = 'IPA' | 'IPS'

export type TipePaket = 'paket' | 'tryout'

export type StatusSesi = 'berlangsung' | 'selesai'

export type PilihanJawaban = 'A' | 'B' | 'C' | 'D'

export type User = {
  id: string
  name: string
  username: string
  password_hash: string
  role: Role
  mapel: Mapel | null
  is_active: boolean
  created_at: string
}

export type Paket = {
  id: string
  title: string
  type: TipePaket
  mapel: Mapel
  is_active: boolean
  created_by: string
  created_at: string
}

export type Soal = {
  id: string
  paket_id: string
  nomor_urut: number
  pertanyaan: string
  pilihan_a: string
  pilihan_b: string
  pilihan_c: string
  pilihan_d: string
  kunci_jawaban: PilihanJawaban
  pembahasan: string
  sub_topik: string
  img_soal_url: string | null
  img_a_url: string | null
  img_b_url: string | null
  img_c_url: string | null
  img_d_url: string | null
  img_pembahasan_url: string | null
  created_at: string
}

export type Sesi = {
  id: string
  user_id: string
  paket_id: string
  skor: number | null
  total_benar: number | null
  status: StatusSesi
  mulai_at: string
  selesai_at: string | null
}

export type Jawaban = {
  id: string
  sesi_id: string
  soal_id: string
  jawaban_siswa: PilihanJawaban | null
  is_benar: boolean | null
  answered_at: string
}

export type SoalImport = {
  nomor_urut: number
  pertanyaan: string
  pilihan_a: string
  pilihan_b: string
  pilihan_c: string
  pilihan_d: string
  kunci_jawaban: PilihanJawaban
  pembahasan: string
  sub_topik: string
  ada_gambar_soal: boolean
  ada_gambar_a: boolean
  ada_gambar_b: boolean
  ada_gambar_c: boolean
  ada_gambar_d: boolean
  ada_gambar_pembahasan: boolean
}