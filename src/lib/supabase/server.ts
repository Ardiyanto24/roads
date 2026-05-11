// src/lib/supabase/server.ts

// Input:   -
// Sistem:  Membuat Supabase server client menggunakan createServerClient dari
//          @supabase/ssr. Membaca cookies dari Next.js cookies() untuk mengelola
//          session. Setiap pemanggilan membuat instance baru.
// Output:  Supabase client instance untuk operasi server-side
// Koneksi: @supabase/ssr, next/headers, Server Components, Route Handlers

import { createServerClient } from '@supabase/ssr'
import { cookies } from 'next/headers'

const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL!
const supabaseAnonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!

export async function createClient() {
  const cookieStore = await cookies()

  return createServerClient(supabaseUrl, supabaseAnonKey, {
    cookies: {
      getAll() {
        return cookieStore.getAll()
      },
      setAll(cookiesToSet) {
        cookiesToSet.forEach(({ name, value, options }) =>
          cookieStore.set(name, value, options)
        )
      },
    },
  })
}