{den, ...}: {
  den.aspects.flatpak.nixos = {
    services.flatpak.enable = true;
  };
}
