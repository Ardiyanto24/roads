// src/app/login/_components/LoginForm.tsx

// Input:   -
// Sistem:  Form login dengan input username dan password. Saat submit, panggil
//          Supabase Auth signInWithPassword. Jika berhasil, query tabel users
//          untuk dapatkan role, lalu redirect ke /siswa/dashboard atau
//          /tentor/dashboard. Jika gagal, tampilkan pesan error di bawah form.
// Output:  JSX — form login dengan 2 input, tombol submit, dan area error
// Koneksi: lib/supabase/client.ts, components/ui/Button.tsx, types/index.ts

'use client'

import { type FormEvent, useState } from 'react'
import { useRouter } from 'next/navigation'
import { createClient } from '@/lib/supabase/client'
import Button from '@/components/ui/Button'

export default function LoginForm() {
  const [username, setUsername] = useState('')
  const [password, setPassword] = useState('')
  const [error, setError] = useState<string | null>(null)
  const [isLoading, setIsLoading] = useState(false)
  const router = useRouter()
  const supabase = createClient()

  async function handleSubmit(e: FormEvent) {
    e.preventDefault()
    setError(null)
    setIsLoading(true)

    // Supabase Auth membutuhkan email, tapi kita gunakan username.
    // Format email dummy agar lolos validasi: username@app.roads
    const email = `${username}@app.roads`

    const { data: authData, error: authError } = await supabase.auth.signInWithPassword({
      email,
      password,
    })

    if (authError || !authData.user) {
      setError(authError?.message === 'Invalid login credentials'
        ? 'Username atau password salah'
        : authError?.message ?? 'Gagal masuk. Silakan coba lagi.'
      )
      setIsLoading(false)
      return
    }

    const { data: user, error: userError } = await supabase
      .from('users')
      .select('role')
      .eq('id', authData.user.id)
      .single()

    if (userError || !user) {
      setError('Akun tidak ditemukan. Hubungi tentor.')
      setIsLoading(false)
      return
    }

    const dashboard = user.role === 'siswa' ? '/siswa/dashboard' : '/tentor/dashboard'
    router.push(dashboard)
  }

  return (
    <form onSubmit={handleSubmit} className="flex flex-col gap-5 w-full max-w-sm">
      {/* Input Username */}
      <div className="flex flex-col gap-1.5">
        <label htmlFor="username" className="text-[#6B7280] text-sm font-medium">
          Username
        </label>
        <input
          id="username"
          type="text"
          value={username}
          onChange={(e) => setUsername(e.target.value)}
          placeholder="Masukkan username"
          required
          autoComplete="username"
          className="
            w-full px-4 py-[10px] rounded-[8px] border border-[#D1D5DB]
            bg-white text-[#1A1A2E] text-[15px] outline-none
            placeholder:text-[#9CA3AF]
            focus:border-[#4F6EF7] focus:ring-2 focus:ring-[#4F6EF7]/20
            transition-all duration-150
          "
        />
      </div>

      {/* Input Password */}
      <div className="flex flex-col gap-1.5">
        <label htmlFor="password" className="text-[#6B7280] text-sm font-medium">
          Password
        </label>
        <input
          id="password"
          type="password"
          value={password}
          onChange={(e) => setPassword(e.target.value)}
          placeholder="Masukkan password"
          required
          autoComplete="current-password"
          className="
            w-full px-4 py-[10px] rounded-[8px] border border-[#D1D5DB]
            bg-white text-[#1A1A2E] text-[15px] outline-none
            placeholder:text-[#9CA3AF]
            focus:border-[#4F6EF7] focus:ring-2 focus:ring-[#4F6EF7]/20
            transition-all duration-150
          "
        />
      </div>

      {/* Error Message */}
      {error && (
        <p className="text-[#EF4444] text-sm text-center">{error}</p>
      )}

      {/* Submit Button */}
      <Button type="submit" disabled={isLoading} className="w-full">
        {isLoading ? 'Memuat...' : 'Masuk'}
      </Button>
    </form>
  )
}