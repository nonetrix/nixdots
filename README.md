# nixdots

![nixdots on Hyprland](./img/screenshot.png)

NixOS configuration for one AMD desktop, built from [den](https://github.com/denful/den)
aspects. It tracks `nixos-unstable` and uses Home Manager for user packages and
dotfiles.

## Stack

| Area | Choice |
| --- | --- |
| Desktop | Hyprland |
| Shell and bar | Dux Modular Shell |
| Login and lock | Dux Greeter and the DMS lock screen |
| Terminal | Ghostty |
| Editors | Neovim and Zed |
| Browser | Helium |
| Theming | Stylix with the Nord base16 palette |
| Audio | PipeWire |
| Development | Node.js, Bun, Python, Rust, Go, C/C++ toolchains |
| Creative | Krita, Blender, GIMP, Inkscape, Kdenlive, OBS Studio, Audacity |
| Gaming | Steam, Heroic, Prism Launcher, gamescope, MangoHud |
| Local models | llama.cpp router and the Strata Terminal, both on ROCm |
| Kernel | CachyOS EAC kernel, signed for Easy Anti-Cheat |
| Boot | systemd-boot |

## Requirements

- NixOS with flakes enabled.
- An AMD RX 6800 or another ROCm-capable GPU. Remove that on NVIDIA or Intel systems.
- The btrfs layout in `hosts/desktop/hardware-configuration.nix`: a single
  NVMe disk with `home` and `nix` subvolumes plus a separate EFI partition.
  Regenerate that file on any other machine.
- The user `noah`, declared in `modules/hosts.nix` and configured by the
  aspect of the same name in `modules/noah.nix`; den matches a user to its
  aspect by name. Feature modules never hardcode the account — they read the
  host's user registry (`host.users`) or use den's `user` class — so changing
  the name only touches those two files.

## Install

```sh
git clone https://github.com/nonetrix/nixdots.git
cd nixdots

sudo nixos-generate-config --show-hardware-config > hosts/desktop/hardware-configuration.nix
./manage.sh build
sudo ./manage.sh switch
```

Do not reuse the checked-in hardware file on a different disk, this can lead to a broken system. Its UUIDs point
at the machine it came from.

## Rebuild

`manage.sh` runs `nixos-rebuild` against `.#desktop`.

```sh
./manage.sh          # build only
./manage.sh switch   # build and activate
./manage.sh boot     # make the next boot use the new generation
./manage.sh update   # update flake.lock, then build
./manage.sh check    # nix flake check
./manage.sh clean    # remove old generations and free store space
```

## Layout

```text
flake.nix                  inputs and flake outputs
flake.lock                 pinned input revisions
manage.sh                  nixos-rebuild wrapper for .#desktop
img/                       screenshots used in the documentation
hosts/desktop/
  default.nix              the host aspect: settings and feature groups
  hardware-configuration.nix disk layout for this machine
modules/
  den.nix                  den flake module
  hosts.nix                host and user declarations
  defaults.nix             state versions and global defaults
  noah.nix                 user aspect and Home Manager modules
  features.nix             optional feature groups chosen by each host
  core/
    gpu-amd.nix            ROCm support for the RX 6800
    kernel.nix             signed CachyOS EAC kernel
    udev.nix               udev rules (OpenRGB)
    sshd.nix               the SSH daemon
    podman.nix             rootless containers
    flatpak.nix            Flatpak
    keyring.nix            GNOME keyring, used by apps that expect one
    bluetooth.nix          Bluetooth stack
    ntp.nix                time synchronisation
    stevenblack.nix        ad-blocking hosts file
  desktop/
    hyprland/
      default.nix          what the Hyprland aspect includes
      session.nix          the compositor, uwsm, and the Lua file list
      idle.nix             hypridle: lock screen timing
      general.lua          gaps, decoration, input
      monitors.lua         monitor names and positions
      rules.lua            window rules
      bindings.lua         key bindings
      workspaces.lua       workspace behaviour
      autostart.lua        startup commands and the login sound
    dms/
      default.nix          what the DMS aspect includes
      shell.nix            the shell: bar, launcher, plugins, and settings
      bar.nix              bar layout
      system.nix           plugin dependencies, pVPN, and ydotool
      greeter.nix          the Dux Greeter login screen
    theming/
      default.nix          what the theming aspect includes
      stylix.nix           palette, fonts, icons, cursor, opacity
      qt.nix               qt6ct and the Breeze style
      strata.nix           Strata file manager palette generated from Stylix
    apps/
      default.nix          what the applications aspect includes
      default-programs.nix   default handlers for common file types
      browsers.nix         Helium, Tor Browser, Ladybird
      creative.nix         Krita, Blender, GIMP, Inkscape, Kdenlive, OBS, Audacity
      gaming.nix           Steam, Heroic, Prism Launcher, gamescope, MangoHud
      media.nix            image, PDF, video, audio, and torrent clients
      tools.nix            utilities, editors, and screenshot tools
      spotify.nix          Spicetify-patched Spotify
      virt-manager.nix     virtual machines
    fcitx.nix              input method (Mozc)
    strata-file-manager.nix  Strata file manager, file chooser, and "Open file location"
    xdg-portal.nix         desktop portals
    assets/start.wav       login sound
  dev/
    development.nix        compilers, interpreters, and package managers
  shell/
    zsh.nix                shell, aliases, and environment variables
    nvim.nix               NixVim
    ghostty.nix            terminal
    yazi.nix               file manager
    btop.nix               system monitor
    packages.nix           CLI packages for the user profile
  services/
    llama-cpp.nix          local models on ROCm
    strata.nix             Strata Terminal, in an FHS environment, as `strata-ai`
                           so it leaves the `strata` command to the file manager
    dsearch.nix            indexed file search for the launcher
    pipewire.nix           audio and its low-latency configuration
  scripts/
    default.nix            packages the scripts below
    tedit.sh               $EDITOR wrapper with a sudo fallback
    brightness-ctrl.sh     DDC/CI brightness for the external displays
    extract.sh             unpacks archives by extension
    sha256-from-url.sh     prints the hash of a downloaded file
```

Each file under `modules/` defines one or more den aspects, and `import-tree`
loads them automatically. Inside a folder, `default.nix` only lists what that
aspect includes; the other files hold the settings themselves. System settings
live in the `nixos` class and user settings in the `homeManager` class, so
neither mixes with the other.

## Notes

`system.stateVersion` and `home.stateVersion` are both `26.11`, the current
release. Nixpkgs still follows `nixos-unstable`, so the Home Manager release
check is disabled. Keep the state versions when updating; they mark the
version a configuration was first installed with, not the version it runs.

`modules/core/kernel.nix` enables `cachyos-eac` from
[`nix-cachyos-kernel`](https://github.com/xddxdd/nix-cachyos-kernel), a
CachyOS-patched kernel signed for Easy Anti-Cheat. That module owns
`boot.kernelPackages`, replaces the running `systemd` with the signed
systemd-boot build, and appends `lockdown=integrity`, `module.sig_enforce=1`,
the `lsm=` list, and the kexec sysctl. It only accepts its own signed
out-of-tree modules, so `ddcci_backlight` is no longer loaded and the
`brightness-ctrl` script keeps using plain DDC/CI through `i2c-dev`.

The kernel comes from the input's `master` branch, which downloads the signed
package from `archive.cachyos.org`. The `release` branch instead points at
`mirror.cachyos.org`, which has served rebuilt copies of the same filename that
fail the pinned hash (`hash mismatch in fixed-output derivation
…linux-cachyos-eac…pkg.tar.zst`). The flake's Hydra builds push to the
`cache.lantian.pub` substituter configured in `hosts/desktop/default.nix`.
Those settings only apply to the system that contains them, so the first switch
has to pass the cache on the command line, otherwise Nix builds the kernel
locally:

```sh
sudo nixos-rebuild switch --flake .#desktop \
  --option substituters https://cache.lantian.pub/lantian \
  --option trusted-public-keys "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
```

After that `./manage.sh` uses the configured substituter on its own. The kernel
is signed for Secure Boot; this machine's firmware has Secure Boot disabled, so
it boots the signed image unverified.

The firewall is enabled and only allows SSH on port 22. SSH accepts keys only
and rejects password and root logins. Add trusted keys to
`~noah/.ssh/authorized_keys` before relying on it.

`hosts/desktop/default.nix` owns this machine's settings and the feature groups
it includes; `hosts/desktop/hardware-configuration.nix` is its disk layout. The
monitor names and positions in `modules/desktop/hyprland/monitors.lua` still
assume this desktop's displays, so move those into a host-specific aspect when
adding a second machine.

## Adding a machine

Create `hosts/<name>/` with a regenerated hardware file and an aspect named
after the host. Include the groups from `modules/features.nix` that the machine
needs, then declare it in `modules/hosts.nix`:

```nix
den.hosts.x86_64-linux.laptop.users.noah = {};
```

Aspects let you pick and choose what you want,
weak laptop for example can exclude the `AI` aspect.

## License

See [License](./License).
