{
  den,
  inputs,
  ...
}: {
  den.aspects.dmsgreeter.nixos = {config, ...}: {
    imports = [inputs.dux-greeter.nixosModules.default];

    # Stylix exports the cursor as a session variable plus a per-user
    # home.pointerCursor, and a greetd session sees neither. Install the theme
    # systemwide and point the greeter's compositor at it.
    environment.systemPackages = [config.stylix.cursor.package];

    # Runs a greetd session with the same Hyprland build as the desktop.
    programs.dms-greeter = {
      enable = true;
      compositor = {
        name = "hyprland";
        # Greeter-only config; the desktop's hyprland.lua and hyprsplit stay out.
        customConfig = ''
          hl.env("DMS_RUN_GREETER", "1")
          hl.env("XCURSOR_THEME", "${config.stylix.cursor.name}")
          hl.env("XCURSOR_SIZE", "${toString config.stylix.cursor.size}")
          hl.env("HYPRCURSOR_THEME", "${config.stylix.cursor.name}")
          hl.env("HYPRCURSOR_SIZE", "${toString config.stylix.cursor.size}")

          hl.config({
            misc = {
              disable_hyprland_logo = true
            }
          })
        '';
      };

      # Share the user's DMS theme, fonts and wallpaper at login.
      configHome = config.users.users.noah.home;
    };
  };
}
