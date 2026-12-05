{
  den,
  inputs,
  ...
}: {
  den.aspects.kernel.nixos = _: {
    imports = [inputs.nix-cachyos-kernel.nixosModules.cachyos-eac];

    # cachyos-eac takes the kernel, systemd, and ZFS from pkgs.cachyosKernels.
    nixpkgs.overlays = [inputs.nix-cachyos-kernel.overlays.pinned];

    # Signed CachyOS kernel for Easy Anti-Cheat. The module sets
    # boot.kernelPackages to linux-cachyos-eac, swaps in the signed systemd,
    # and adds the lockdown and module-signing kernel parameters.
    cachyos-eac.enable = true;

    # ddcutil, used by brightness-ctrl, needs the i2c character devices.
    boot.kernelModules = ["i2c-dev"];
  };
}
