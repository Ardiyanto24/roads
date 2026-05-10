#!/bin/bash

# .claude/hooks/auto-commit.sh
#
# Input:   Tidak ada argumen langsung. Membaca daftar file staged dari git.
#          Dipanggil otomatis oleh Claude Code via Stop hook
#          setiap kali Claude selesai merespons (satu turn selesai).
# Sistem:  Cek apakah ada file yang sudah dimodifikasi tapi belum di-commit.
#          Untuk setiap file yang dimodifikasi, lint terlebih dahulu.
#          Jika lint pass, commit file tersebut satu per satu.
#          Jika tidak ada file yang perlu di-commit, exit diam-diam (exit 0).
# Output:  Git commits per file. Tidak ada output jika tidak ada yang perlu di-commit.
# Koneksi: Dipanggil oleh .claude/settings.json (Stop hook)
#          Memanggil .claude/hooks/post-write.sh untuk lint per file

set -e

ROOT_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT_DIR"

# Ambil daftar file yang dimodifikasi tapi belum di-commit
MODIFIED=$(git diff --name-only 2>/dev/null)
UNTRACKED=$(git ls-files --others --exclude-standard 2>/dev/null)
ALL_FILES=$(echo -e "$MODIFIED\n$UNTRACKED" | grep -v '^$' | sort -u)

if [ -z "$ALL_FILES" ]; then
  # Tidak ada yang perlu di-commit, diam-diam exit
  exit 0
fi

echo "[auto-commit] File yang belum di-commit:"
echo "$ALL_FILES"
echo ""

COMMITTED=0
FAILED=0

while IFS= read -r FILE; do
  [ -z "$FILE" ] && continue
  [ ! -f "$FILE" ] && continue

  # Tentukan type commit berdasarkan ekstensi dan path
  TYPE="feat"
  if [[ "$FILE" == *.md ]]; then
    TYPE="docs"
  elif [[ "$FILE" == *.json || "$FILE" == *.config.* || "$FILE" == ".env*" ]]; then
    TYPE="chore"
  elif [[ "$FILE" == *migration* || "$FILE" == *.sql ]]; then
    TYPE="chore"
  fi

  # Tentukan scope berdasarkan path
  SCOPE="app"
  if [[ "$FILE" == src/app/siswa/* || "$FILE" == src/components/siswa/* ]]; then
    SCOPE="siswa"
  elif [[ "$FILE" == src/app/tentor/* || "$FILE" == src/components/tentor/* ]]; then
    SCOPE="tentor"
  elif [[ "$FILE" == src/hooks/* ]]; then
    SCOPE="hooks"
  elif [[ "$FILE" == src/lib/* ]]; then
    SCOPE="lib"
  elif [[ "$FILE" == src/types/* ]]; then
    SCOPE="types"
  elif [[ "$FILE" == src/app/login/* ]]; then
    SCOPE="auth"
  elif [[ "$FILE" == supabase/* ]]; then
    SCOPE="db"
  elif [[ "$FILE" == docs/* ]]; then
    SCOPE="docs"
  elif [[ "$FILE" == .claude/* ]]; then
    SCOPE="claude"
  fi

  # Lint dulu untuk file TS/TSX
  if [[ "$FILE" == *.ts || "$FILE" == *.tsx ]]; then
    bash .claude/hooks/post-write.sh "$FILE" || {
      echo "[auto-commit] Lint gagal untuk $FILE — skip commit file ini."
      FAILED=$((FAILED + 1))
      continue
    }
  fi

  # Buat deskripsi commit dari nama file
  FILENAME=$(basename "$FILE" | sed 's/\.[^.]*$//')
  DESC="update $FILENAME"

  git add "$FILE"
  git commit -m "$TYPE($SCOPE): $DESC"
  echo "[auto-commit] ✓ Committed: $FILE"
  COMMITTED=$((COMMITTED + 1))

done <<< "$ALL_FILES"

echo ""
echo "[auto-commit] Selesai — $COMMITTED file di-commit, $FAILED file dilewati."