{den, ...}: {
  den.aspects.lucioleTheme.homeManager = {config, ...}: let
    colors = config.lib.stylix.colors;
  in {
    # Luciole reads its palette from ~/.config/luciole/colors.toml. Its font,
    # size and icon theme come from the GNOME and GTK settings Stylix writes,
    # so only the colors need generating. "auto" in Luciole reads [colors].
    xdg.configFile."luciole/colors.toml".text = ''
      # Generated from the Stylix palette.
      [colors]
      primary = "#${colors.base0D}"
      on_primary = "#${colors.base00}"
      primary_container = "#${colors.base02}"
      on_primary_container = "#${colors.base0D}"

      secondary = "#${colors.base0C}"
      on_secondary = "#${colors.base00}"
      secondary_container = "#${colors.base02}"
      on_secondary_container = "#${colors.base0C}"

      tertiary = "#${colors.base0E}"
      on_tertiary = "#${colors.base00}"
      tertiary_container = "#${colors.base02}"
      on_tertiary_container = "#${colors.base0E}"

      error = "#${colors.base08}"
      on_error = "#${colors.base00}"
      error_container = "#${colors.base01}"
      on_error_container = "#${colors.base08}"

      surface = "#${colors.base00}"
      surface_container_low = "#${colors.base01}"
      surface_container = "#${colors.base02}"
      surface_container_high = "#${colors.base03}"
      surface_container_highest = "#${colors.base03}"
      on_surface = "#${colors.base06}"
      on_surface_variant = "#${colors.base04}"

      outline_variant = "#${colors.base03}"
      hover = "#${colors.base0D}"
      on_hover = "#${colors.base00}"
      shadow = "#000000"
      scrim = "#000000"
    '';
  };
}
