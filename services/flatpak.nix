{...}: let
  global = import ../global-var.nix;
in {
  services.flatpak.enable = true;
}
