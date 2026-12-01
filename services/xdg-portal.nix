{pkgs, ...}: {
  xdg.portal = {
    xdgOpenUsePortal = true;
    enable = true;
    configPackages = [pkgs.xdg-desktop-portal-gtk pkgs.xdg-desktop-portal-hyprland];
    config = {
      hyprland = {
        default = [
          "hyprland;gtk"
        ];
        # Folio (graphical/folio.nix) provides the file chooser instead of
        # GTK's dialog: `folio chooser` over its own portal backend.
        "org.freedesktop.impl.portal.FileChooser" = [
          "folio"
        ];
      };
    };
  };

  # Fix for https://github.com/NixOS/nixpkgs/issues/189851
  systemd.user.settings.Manager.DefaultEnvironment =
    "PATH=/run/wrappers/bin:/etc/profiles/per-user/%u/bin:/nix/var/nix/profiles/default/bin:/run/current-system/sw/bin";
}
