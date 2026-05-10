#!/bin/bash

# .claude/hooks/post-write.sh
#
# Input:   $1 = path file yang baru ditulis atau diedit
#          Dipanggil otomatis oleh Claude Code via PostToolUse hook
#          setiap kali Claude menulis atau mengedit file.
# Sistem:  Jalankan ESLint dan Prettier pada file tersebut.
#          Jika file bukan .ts/.tsx, langsung exit 0 (tidak perlu lint).
#          Exit 1 jika ada error agar Claude tahu ada masalah dan memperbaikinya.
# Output:  Stdout hasil lint. Exit 0 jika bersih, exit 1 jika ada error.
# Koneksi: Dipanggil oleh .claude/settings.json (PostToolUse hook)

set -e

FILE=$1

# Kalau tidak ada file, skip
if [ -z "$FILE" ]; then
  exit 0
fi

# Hanya lint file TypeScript/TSX
if [[ "$FILE" != *.ts && "$FILE" != *.tsx ]]; then
  exit 0
fi

# Pastikan file benar-benar ada
if [ ! -f "$FILE" ]; then
  exit 0
fi

echo "[post-write] Lint: $FILE"

npx eslint "$FILE" --max-warnings 0 || {
  echo "[post-write] ESLint error — Claude harus perbaiki sebelum lanjut."
  exit 1
}

npx prettier --check "$FILE" || {
  echo "[post-write] Prettier error — jalankan: npx prettier --write $FILE"
  exit 1
}

if npx tsc --noEmit --project tsconfig.json 2>&1 | grep -q "error TS"; then
  echo "[post-write] TypeScript error ditemukan:"
  npx tsc --noEmit --project tsconfig.json
  exit 1
fi

echo "[post-write] Bersih — $FILE"