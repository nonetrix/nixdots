#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
export NIX_CONFIG="experimental-features = nix-command flakes"
FLAKE="$(pwd)#desktop"

usage() {
  cat <<'EOF'
Usage: ./manage.sh [command]

Commands:
  build    Build the system without touching the running system (default)
  switch   Build and activate the new system (requires root)
  boot     Build and make it the default for the next boot (requires root)
  update   Update flake.lock, then build
  check    Run `nix flake check`
  clean    Remove old generations and free store space
  help     Show this message
EOF
}

case "${1:-build}" in
  build) nixos-rebuild build --flake "$FLAKE" ;;
  switch) sudo nixos-rebuild switch --flake "$FLAKE" ;;
  boot) sudo nixos-rebuild boot --flake "$FLAKE" ;;
  update)
    nix flake update
    nixos-rebuild build --flake "$FLAKE"
    ;;
  check) nix flake check ;;
  clean)
    nix-collect-garbage --delete-old
    sudo nix-collect-garbage --delete-old
    sudo /run/current-system/bin/switch-to-configuration boot
    ;;
  help | -h | --help) usage ;;
  *)
    echo "Unknown command: $1" >&2
    usage >&2
    exit 1
    ;;
esac
