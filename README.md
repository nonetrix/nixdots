# nixdots

Personal NixOS configuration for a single AMD desktop. It is built as a flake
and tracks `nixos-unstable`.

## Stack

| Area | Choice |
| --- | --- |
| System | NixOS, `nixos-unstable`, systemd-boot |
| Desktop | Hyprland with Lua configuration |
| Shell / bar | Dux Modular Shell (DMS), enabled via Home Manager |
| Login / lock | Dux Greeter (greetd) + DMS lock screen |
| Terminal | Ghostty |
| Editors | NixVim, Zed |
| Browser | Helium (from NUR: `nur.repos.bandithedoge.helium-bin`) |
| Image viewer | imv |
| Theming | Stylix with the base16 **nord** scheme |
| Local LLM | llama.cpp router serving Ternary Bonsai 2.5 27B Q2_0 |
| Audio | PipeWire |
| Boot loader | systemd-boot with EFI |

Theming is centralized in [`theming.nix`](./theming.nix). Applications that
previously carried their own Catppuccin themes now derive their colors from
Stylix. DMS's wallpaper-based dynamic theming is disabled so it doesn't
conflict with Stylix; instead, Stylix's `dank-material-shell` target supplies
DMS's theme, fonts and opacities declaratively.

## Requirements

- NixOS with flakes enabled.
- An AMD GPU with ROCm (the llama.cpp router is built with ROCm support).
- The disk layout described in [`hardware-configuration.nix`](./hardware-configuration.nix):
  a btrfs-on-NVMe drive with `home` and `nix` subvolumes and a separate EFI
  partition. If your disks differ, regenerate that file with
  `nixos-generate-config` before building.
- The username is defined in [`global-var.nix`](./global-var.nix) (`noah`).

## Usage

```sh
git clone https://github.com/nonetrix/nixdots.git
cd nixdots

./rebuild.sh          # build only
./rebuild.sh switch   # build and activate (asks for root)
```

`rebuild.sh` also supports `boot`, `update` (refresh `flake.lock` then build),
and `check`. Run `./rebuild.sh help` for the full list.

Equivalent manual commands:

```sh
nixos-rebuild build --flake .#nixos
sudo nixos-rebuild switch --flake .#nixos
```

`system.stateVersion` and `home.stateVersion` are set to `26.11`, matching the
Home Manager release. Nixpkgs still tracks `nixos-unstable`, so NixVim's
release check is disabled explicitly; don't bump the state versions further
without migrating the versioned Home Manager defaults first.

## Layout

- `flake.nix` / `flake.lock` — inputs and the `nixosConfigurations.nixos` host.
- `configuration.nix` — module list and system-wide settings.
- `theming.nix` — Stylix configuration and shared theme values.
- `hardware-configuration.nix` — disk UUIDs and filesystems.
- `graphical/` — desktop, applications, Hyprland, DMS shell config.
- `terminal/` — shell, editor, CLI tools.
- `services/` — system services, including Dux Greeter and the llama.cpp router.
- `misc/` — default applications and small shell-script packages.
- `language-support/` — input methods.
- `rebuild.sh` — build/switch helper.
- `clean.sh` — garbage collection helper.

The `result` symlink and `result-*` outputs are ignored by Git.

## License

See [`License`](./License).
