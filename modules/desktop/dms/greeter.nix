{
  den,
  inputs,
  ...
}: {
  den.aspects.dmsgreeter.nixos = {
    host,
    lib,
    config,
    ...
  }: let
    # The greetd session shares the interactive user's DMS config at login.
    # This machine declares exactly one user, in modules/hosts.nix.
    interactiveUser = lib.head (lib.attrValues host.users);
  in {
    imports = [inputs.dux-greeter.nixosModules.default];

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
          hl.env("XCURSOR_PATH", "${config.stylix.cursor.package}/share/icons")

          hl.config({
            misc = {
              disable_hyprland_logo = true
            }
          })
        '';
      };

      # Share the user's DMS theme, fonts and wallpaper at login.
      configHome = config.users.users.${interactiveUser.userName}.home;
    };
  };
}
