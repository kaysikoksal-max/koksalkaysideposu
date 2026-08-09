#!/bin/bash
# Stok-Satis Paneli — Claude Code on the web oturum baslangic hook'u
# v1.0 · 2026-08-09
set -euo pipefail

# Yalniz uzak ortamda (Dispatch / Claude Code on the web) calis.
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

cd "${CLAUDE_PROJECT_DIR:-.}"

# Kod henuz push edilmediyse sessizce cik — hook bos repoda kirilmasin.
if [ ! -f package.json ]; then
  echo "package.json yok — bagimlilik kurulumu atlandi (kaynak henuz push edilmemis)."
  exit 0
fi

# Onbellege dost: npm ci degil npm install (container state hook sonrasi cachelenir).
npm install --no-audit --no-fund

# Next.js telemetrisi uzak oturumda gereksiz.
echo 'export NEXT_TELEMETRY_DISABLED=1' >> "${CLAUDE_ENV_FILE:-/dev/null}"

echo "Bagimliliklar hazir."
