{den, ...}: {
  den.aspects.udev.nixos = {pkgs, ...}: {
    # The OpenRGB package ships its udev rules, so listing the package keeps
    # the rules and the binary in sync.
    services.udev.packages = [pkgs.openrgb];
  };
}
