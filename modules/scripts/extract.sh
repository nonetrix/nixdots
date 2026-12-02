#!/usr/bin/env bash
# extract - unpack archives based on their extension.
set -uo pipefail

die() {
  printf 'extract: %s\n' "$*" >&2
  exit 1
}

usage() {
  cat <<'EOF'
Usage: extract <archive>...

Supported: .tar.bz2 .tbz2 .tar.gz .tgz .tar.xz .txz .tar.zst .tzst .tar
           .bz2 .gz .xz .zst .zip .rar .7z .Z
EOF
}

if (($# == 0)); then
  usage >&2
  exit 1
fi

status=0
rc=0

for file in "$@"; do
  # A leading dash would be read as an option by every tool below.
  [[ $file == -* ]] && file="./$file"

  if [[ ! -e $file ]]; then
    printf 'extract: %s: no such file\n' "$file" >&2
    status=1
    continue
  fi

  if [[ -d $file ]]; then
    printf 'extract: %s: is a directory\n' "$file" >&2
    status=1
    continue
  fi

  lower=${file,,}
  rc=0

  case $lower in
    *.tar.bz2 | *.tbz2) tar -xjf "$file" ;;
    *.tar.gz | *.tgz) tar -xzf "$file" ;;
    *.tar.xz | *.txz) tar -xJf "$file" ;;
    *.tar.zst | *.tzst) tar --zstd -xf "$file" ;;
    *.tar) tar -xf "$file" ;;
    *.bz2) bunzip2 "$file" ;;
    *.gz) gunzip "$file" ;;
    *.xz) unxz "$file" ;;
    *.zst) unzstd "$file" ;;
    *.zip) unzip "$file" ;;
    *.rar) unrar x "$file" ;;
    *.7z) 7z x "$file" ;;
    *.z)
      if command -v uncompress >/dev/null 2>&1; then
        uncompress "$file"
      else
        printf "extract: %s: .Z archives need ncompress, which is not installed\n" "$file" >&2
        rc=1
      fi
      ;;
    *)
      printf 'extract: %s: unsupported archive type\n' "$file" >&2
      rc=1
      ;;
  esac

  if ((rc != 0)); then
    printf 'extract: %s: extraction failed (exit %d)\n' "$file" "$rc" >&2
    status=1
  fi
done

exit "$status"
