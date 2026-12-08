{den, ...}: {
  den.aspects.xdgPortal.nixos = {pkgs, ...}: {
    xdg.portal = {
      enable = true;
      xdgOpenUsePortal = true;
      configPackages = [pkgs.xdg-desktop-portal-gtk pkgs.xdg-desktop-portal-hyprland];

      config.hyprland = {
        default = ["hyprland;gtk"];
        # Luciole serves the file chooser through its own portal backend,
        # falling back to GTK when it is not running.
        "org.freedesktop.impl.portal.FileChooser" = ["luciole" "gtk"];
      };
    };

    # Work around https://github.com/NixOS/nixpkgs/issues/189851: user
    # services start without the wrapper and profile directories on PATH.
    systemd.user.settings.Manager.DefaultEnvironment = "PATH=/run/wrappers/bin:/etc/profiles/per-user/%u/bin:/nix/var/nix/profiles/default/bin:/run/current-system/sw/bin";
  };
}
