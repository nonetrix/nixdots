#!/usr/bin/env bash
# brightness-ctrl - adjust DDC/CI brightness on the external displays.
set -uo pipefail

displays=(2 1)
step=10

die() {
  printf 'brightness-ctrl: %s\n' "$*" >&2
  exit 1
}

usage() {
  cat <<'EOF'
Usage: brightness-ctrl {up|down|full|status|set <0-100>}
EOF
}

command -v ddcutil >/dev/null 2>&1 || die 'ddcutil not found in PATH'

lock="${XDG_RUNTIME_DIR:-/tmp}/brightness-ctrl.lock"
exec 9>"$lock" || die "cannot open lock file: $lock"
flock -w 10 9 || die 'timed out waiting for another ddcutil run to finish'

rc=0
run() {
  for d in "${displays[@]}"; do
    ddcutil --display "$d" "$@" ||
      {
        printf 'brightness-ctrl: display %s: ddcutil %s failed\n' "$d" "$*" >&2
        rc=1
      }
  done
}

case ${1:-} in
  up)
    run setvcp 10 + "$step"
    ;;
  down)
    run setvcp 10 - "$step"
    ;;
  full)
    run setvcp 10 100
    ;;
  status)
    run getvcp 10
    ;;
  set)
    [[ ${2:-} =~ ^[0-9]+$ ]] || die 'set needs a numeric value between 0 and 100'
    (($2 <= 100)) || die 'value must be between 0 and 100'
    run setvcp 10 "$2"
    ;;
  *)
    usage >&2
    exit 1
    ;;
esac

exit "$rc"
