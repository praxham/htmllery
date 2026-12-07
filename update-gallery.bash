#!/usr/bin/env bash
# Writes all folders and media paths into the MEDIA array in gallery.html.
# Usage: bash update-gallery.sh   (keep this next to gallery.html)
set -euo pipefail
cd "$(dirname "$0")"

html=gallery.html
grep -q 'MEDIA:START' "$html" && grep -q 'MEDIA:END' "$html" || {
  echo "Error: $html has no MEDIA markers. Use the new gallery gallery.html." >&2
  exit 1
}

list=$(mktemp)
out=$(mktemp)
trap 'rm -f "$list" "$out"' EXIT

{
  echo '    const MEDIA = ['
  # Skip hidden entries and names containing newlines. Folders get a trailing "/".
  find . -mindepth 1 \( -name '.*' -o -name $'*\n*' \) -prune -o \
    \( -type d -printf '%P/\n' \) -o \
    \( -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.gif' \
       -o -iname '*.webp' -o -iname '*.bmp' -o -iname '*.avif' -o -iname '*.svg' \
       -o -iname '*.mp4' -o -iname '*.webm' -o -iname '*.mov' -o -iname '*.m4v' \
       -o -iname '*.ogv' -o -iname '*.mkv' \) -printf '%P\n' \) |
    LC_ALL=C sort |
    sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' -e 's/</\\u003c/g' -e 's/\t/\\t/g' -e 's/.*/      "&",/'
  echo '    ];'
} > "$list"

awk -v list="$list" '
  /\/\* MEDIA:START \*\// && !done { print; while ((getline line < list) > 0) print line; skip = 1; next }
  /\/\* MEDIA:END \*\//   && skip  { skip = 0; done = 1 }
  !skip
' "$html" > "$out"

cat "$out" > "$html"
echo "Wrote $(($(wc -l < "$list") - 2)) paths to $html"