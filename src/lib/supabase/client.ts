// src/lib/supabase/client.ts

// Input:   -
// Sistem:  Membuat Supabase browser client menggunakan createBrowserClient dari
//          @supabase/ssr. Mengambil URL dan anon key dari environment variables.
// Output:  Supabase client instance untuk operasi client-side (browser)
// Koneksi: @supabase/ssr, Client Components yang butuh akses Supabase

'use client'

import { createBrowserClient } from '@supabase/ssr'

const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL!
const supabaseAnonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!

export function createClient() {
  return createBrowserClient(supabaseUrl, supabaseAnonKey)
}