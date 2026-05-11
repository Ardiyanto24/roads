// src/app/login/page.tsx

// Input:   -
// Sistem:  Server Component yang merender halaman login dengan logo,
//          judul, dan LoginForm client component. Font Inter di-load
//          via next/font/google.
// Output:  JSX — halaman login fullscreen dengan background #F8F7FF
// Koneksi: login/_components/LoginForm.tsx

import { Inter } from 'next/font/google'
import LoginForm from './_components/LoginForm'

const inter = Inter({ subsets: ['latin'] })

export default function LoginPage() {
  return (
    <main
      className={`
        ${inter.className}
        min-h-screen bg-[#F8F7FF]
        flex flex-col items-center justify-center
        px-6
      `.trim()}
    >
      <div className="flex flex-col items-center gap-8 w-full max-w-sm">
        {/* Logo & Title */}
        <div className="flex flex-col items-center gap-2">
          <div
            className="
              w-16 h-16 rounded-[20px] bg-[#4F6EF7]
              flex items-center justify-center
              text-white text-2xl font-bold
            "
            aria-hidden="true"
          >
            R
          </div>
          <h1 className="text-[#1A1A2E] text-[24px] font-bold leading-tight">
            Roads
          </h1>
          <p className="text-[#6B7280] text-sm">
            Latihan soal OSN SD
          </p>
        </div>

        {/* Login Form */}
        <LoginForm />
      </div>
    </main>
  )
}