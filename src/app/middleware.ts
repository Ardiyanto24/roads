// src/app/middleware.ts

// Input:   request (NextRequest) dari setiap rute yang cocok dengan config.matcher
// Sistem:  Cek session Supabase dari cookie via createClient(). Jika tidak ada session,
//          redirect ke /login. Jika ada, query tabel users untuk role dan is_active.
//          Siswa hanya bisa akses /siswa/*, tentor hanya /tentor/*.
//          is_active = false redirect ke /login. Jika sudah login akses /login,
//          redirect ke dashboard sesuai role.
// Output:  NextResponse.next() untuk akses diizinkan, atau NextResponse.redirect()
// Koneksi: lib/supabase/server.ts, next/server

import { type NextRequest, NextResponse } from 'next/server'
import { createClient } from '@/lib/supabase/server'

export async function middleware(request: NextRequest) {
  const { pathname } = request.nextUrl
  const supabase = await createClient()
  const { data: { session } } = await supabase.auth.getSession()

  if (!session) {
    if (pathname === '/login') return NextResponse.next()
    return NextResponse.redirect(new URL('/login', request.url))
  }

  const { data: user } = await supabase
    .from('users')
    .select('role, is_active')
    .eq('id', session.user.id)
    .single()

  if (!user || !user.is_active) {
    return NextResponse.redirect(new URL('/login', request.url))
  }

  const role = user.role

  if (pathname === '/login') {
    const dashboard = role === 'siswa' ? '/siswa/dashboard' : '/tentor/dashboard'
    return NextResponse.redirect(new URL(dashboard, request.url))
  }

  if (pathname.startsWith('/siswa')) {
    if (role === 'siswa') return NextResponse.next()
    return NextResponse.redirect(new URL('/tentor/dashboard', request.url))
  }

  if (pathname.startsWith('/tentor')) {
    if (role === 'tentor') return NextResponse.next()
    return NextResponse.redirect(new URL('/siswa/dashboard', request.url))
  }

  const fallbackDashboard = role === 'siswa' ? '/siswa/dashboard' : '/tentor/dashboard'
  return NextResponse.redirect(new URL(fallbackDashboard, request.url))
}

export const config = {
  matcher: ['/', '/login', '/siswa/:path*', '/tentor/:path*'],
}
