#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
version="${1:?version required}"
tag="${2:?tag required}"
outdir="${3:?output directory required}"
: "$tag"

: "${COMMIT:?COMMIT is required}"
: "${DATE:?DATE is required}"
: "${SOURCE_DATE_EPOCH:?SOURCE_DATE_EPOCH is required}"

cd "$root"
test -f backend/cmd/server/web/index.html || {
  echo "backend/cmd/server/web is missing; run scripts/release-prepare.sh first" >&2
  exit 1
}

mkdir -p "$outdir"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

targets=(
  "linux-amd64|linux|amd64||tar.gz|opensync"
  "linux-arm64|linux|arm64||tar.gz|opensync"
  "linux-armv7|linux|arm|7|tar.gz|opensync"
  "darwin-amd64|darwin|amd64||tar.gz|opensync"
  "darwin-arm64|darwin|arm64||tar.gz|opensync"
  "windows-amd64|windows|amd64||zip|opensync.exe"
  "windows-arm64|windows|arm64||zip|opensync.exe"
)

for spec in "${targets[@]}"; do
  IFS='|' read -r id goos goarch goarm archive binary <<<"$spec"
  name="opensync_${version}_${id}"
  pkg="$work/$name"
  mkdir -p "$pkg"

  echo "[release] building $id"
  build_env=(CGO_ENABLED=0 GOOS="$goos" GOARCH="$goarch")
  [ -n "$goarm" ] && build_env+=(GOARM="$goarm")
  env "${build_env[@]}" go -C backend build -trimpath -ldflags="-s -w" \
    -o "$pkg/$binary" ./cmd/server
  cp README.md README.en.md "$pkg/"
  find "$pkg" -exec touch -d "@$SOURCE_DATE_EPOCH" {} +

  if [ "$archive" = "tar.gz" ]; then
    (cd "$work" && tar --sort=name --mtime="@$SOURCE_DATE_EPOCH" --owner=0 --group=0 --numeric-owner -cf - "$name" | gzip -n -9 > "$outdir/$name.tar.gz")
    file="$name.tar.gz"
  else
    (cd "$work" && TZ=UTC zip -X -q -r "$outdir/$name.zip" "$name")
    file="$name.zip"
  fi
  (cd "$outdir" && sha256sum "$file" > "$file.sha256")
done

echo "[release] built $(find "$outdir" -maxdepth 1 -type f | wc -l) files for $version"
