#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
version="${1:?version required}"
cd "$root/frontend"

echo "[release] installing frontend dependencies"
npm ci
echo "[release] building frontend for $version"
npm run build

test -f "$root/backend/cmd/server/web/index.html"
