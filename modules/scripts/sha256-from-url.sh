#!/usr/bin/env bash
# sha256-from-url - print the SHA-256 of a file at a URL.
set -uo pipefail

if [ $# -ne 1 ]; then
  printf 'Usage: %s <URL>\n' "${0##*/}" >&2
  exit 1
fi

url=$1

tmp=$(mktemp) || exit 1
trap 'rm -f "$tmp"' EXIT

# -f so a 404 page is not hashed in place of the file.
err=$(curl -fsSL --retry 3 --retry-delay 2 --connect-timeout 10 --max-time 600 \
  -o "$tmp" "$url" 2>&1)
status=$?

hash=$(sha256sum "$tmp")
hash=${hash%% *}
size=$(wc -c <"$tmp")

if ((status != 0)); then
  printf '%s  -  [download failed: this hash is over %d bytes received, not the whole file]\n' \
    "$hash" "$size"

  printf 'sha256-from-url: download failed (curl exit %d, %d bytes received)\n' \
    "$status" "$size" >&2
  printf 'sha256-from-url: the hash above is not of the complete file possibly - proceed with caution\n' >&2
  if [ -n "$err" ]; then
    printf '%s\n' "$err" | sed 's/^/  /' >&2
  fi
  exit 1
fi

printf '%s  -\n' "$hash"
