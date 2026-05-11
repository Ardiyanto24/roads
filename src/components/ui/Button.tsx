// src/components/ui/Button.tsx

// Input:   variant ('primer'|'sekunder'|'bahaya'), size ('md'|'sm'), disabled,
//          className, children, dan semua native button props
// Sistem:  Render tombol dengan styling sesuai variant dan size. Primer =
//          bg #4F6EF7 text putih, Sekunder = border #D1D5DB text #1A1A2E,
//          Bahaya = bg #EF4444 text putih. Size md = 20px radius, sm = 8px.
//          Jika disabled, opacity dikurangi dan pointer dinonaktifkan.
// Output:  JSX — elemen <button> dengan class Tailwind yang sesuai
// Koneksi: types/index.ts (tidak langsung)

import { type ButtonHTMLAttributes, type ReactNode } from 'react'

type ButtonVariant = 'primer' | 'sekunder' | 'bahaya'
type ButtonSize = 'md' | 'sm'

type ButtonProps = {
  variant?: ButtonVariant
  size?: ButtonSize
  children: ReactNode
  className?: string
} & ButtonHTMLAttributes<HTMLButtonElement>

const variantStyles: Record<ButtonVariant, string> = {
  primer:
    'bg-[#4F6EF7] text-white hover:bg-[#3D5BD9] active:bg-[#2F4CC4]',
  sekunder:
    'bg-transparent text-[#1A1A2E] border border-[#D1D5DB] hover:bg-[#F9FAFB] active:bg-[#F3F4F6]',
  bahaya:
    'bg-[#EF4444] text-white hover:bg-[#DC2626] active:bg-[#B91C1C]',
}

const sizeStyles: Record<ButtonSize, string> = {
  md: 'px-6 py-[10px] rounded-[20px] text-sm font-medium',
  sm: 'px-4 py-[6px] rounded-[8px] text-sm font-medium',
}

export default function Button({
  variant = 'primer',
  size = 'md',
  children,
  className = '',
  disabled = false,
  ...nativeProps
}: ButtonProps) {
  return (
    <button
      className={`
        inline-flex items-center justify-center
        transition-colors duration-150
        disabled:opacity-50 disabled:cursor-not-allowed
        ${variantStyles[variant]}
        ${sizeStyles[size]}
        ${className}
      `.trim()}
      disabled={disabled}
      {...nativeProps}
    >
      {children}
    </button>
  )
}