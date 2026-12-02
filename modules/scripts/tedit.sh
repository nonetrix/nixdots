#!/usr/bin/env bash
# tedit - open files in $EDITOR, falling back to sudo for read-only paths.
set -uo pipefail

editor=${EDITOR:-nvim}

die() {
  printf 'tedit: %s\n' "$*" >&2
  exit 1
}

# Options that take a separate argument ("-c 'set nu'"). Their argument must
# not be mistaken for a file path.
opts_with_arg=( -c --cmd -u -i -t -w -W -S --listen --startuptime --server )

args=()     # everything, forwarded to the editor
files=()    # just the path operands
end_opts=0
swallow=0

for arg in "$@"; do
  if ((swallow)); then
    args+=("$arg")
    swallow=0
    continue
  fi

  if ((end_opts)); then
    args+=("$arg")
    files+=("$arg")
    continue
  fi

  case $arg in
    --)
      end_opts=1
      args+=("$arg")
      ;;
    -h | --help)
      cat <<'EOF'
Usage: tedit [editor-options] <file>...

Open the given files in $EDITOR. If a file is not writable (or its parent
directory is not writable, for new files), you are offered sudo instead.
All arguments are forwarded to the editor unchanged.
EOF
      exit 0
      ;;
    -*)
      args+=("$arg")
      for o in "${opts_with_arg[@]}"; do
        if [[ $arg == "$o" ]]; then
          swallow=1
          break
        fi
      done
      ;;
    +*)
      # Line/command position such as +42 or +Man!.
      args+=("$arg")
      ;;
    *)
      args+=("$arg")
      files+=("$arg")
      ;;
  esac
done

# unquoted so $editor may hold "nvim -R".
if ((${#files[@]} == 0)); then
  exec $editor "${args[@]}"
fi

needs_root=0
for f in "${files[@]}"; do
  target=$f

  if [[ -L $f ]]; then
    target=$(readlink -f -- "$f") || true
    [[ -n $target ]] || die "cannot resolve symlink: $f"
    [[ -e $target ]] || {
      [[ -w $(dirname -- "$target") ]] || needs_root=1
      continue
    }
  fi

  if [[ -d $target ]]; then
    die "not a file: $f"
  fi

  if [[ -e $target ]]; then
    [[ -w $target ]] || needs_root=1
  else
    [[ -w $(dirname -- "$target") ]] || needs_root=1
  fi
done

if ((needs_root == 0)); then
  exec $editor "${args[@]}"
fi

if [[ ! -t 0 ]]; then
  die "not writable by $(id -un); re-run with sudo"
fi

printf 'This file cannot be written to as the current user.\n'
read -r -p 'Open it as root instead? [Y/n] ' choice
case ${choice:-y} in
  [Yy]* | '') ;;
  *)
    echo 'Exiting without editing the file.'
    exit 0
    ;;
esac

# sudoedit understands paths only, so editor options are dropped here.
exec sudo -e -- "${files[@]}"
