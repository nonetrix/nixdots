{...}: let
  global = import ../global-var.nix;
in {
  # Replaces tuigreet with Dux Greeter: a graphical greetd session running
  # under the same Hyprland build as the desktop (see programs.hyprland.package).
  programs.dms-greeter = {
    enable = true;
    compositor = {
      name = "hyprland";
      # Greeter-only config: don't load the desktop's hyprland.lua/hyprsplit.
      customConfig = ''
        hl.env("DMS_RUN_GREETER", "1")

        hl.config({
          misc = {
            disable_hyprland_logo = true
          }
        })
      '';
    };
    # Pick up the user's DMS theme, fonts and wallpaper at the login screen.
    configHome = "/home/${global.username}";
  };
}
