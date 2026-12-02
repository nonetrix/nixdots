{den, ...}: {
  den.aspects.omarchyTheme.homeManager = {
    config,
    lib,
    ...
  }: let
    colors = config.lib.stylix.colors;

    # Omarchy apps read their theme from ~/.local/state/omarchy/current/theme,
    # so one generated pair of files themes all of them. Folio's base text is
    # 13px at scale 1.0 and shell.toml takes a pixel size; Stylix sizes are
    # points, which Qt renders at 4/3 pixels each.
    baseSize = let
      points = config.stylix.fonts.sizes.applications;
    in
      toString (builtins.floor (points * 16.0 / 13.0 + 0.5));

    omarchyColors = {
      # base16 runs from dark to light.
      dark_background = colors.base00;
      background = colors.base01;
      lighter_background = colors.base02;
      foreground = colors.base04;
      bright_foreground = colors.base06;
      accent = colors.base0D;
      red = colors.base08;
      orange = colors.base09;
      yellow = colors.base0A;
      blue = colors.base0D;
      magenta = colors.base0E;
      cyan = colors.base0C;
    };
  in {
    xdg.stateFile."omarchy/current/theme/colors.toml".text = ''
      # Generated from the Stylix palette; Omarchy apps read colors.toml.
      ${lib.generators.toKeyValue {
          mkKeyValue = key: value: ''${key} = "#${value}"'';
        }
        omarchyColors}
      mode = "dark"
    '';

    # Without this, apps fall back to scaling from the system fixed font and
    # the Folio portal chooser draws at a different size than its main window.
    xdg.stateFile."omarchy/current/theme/shell.toml".text = ''
      [font]
      base-size = ${baseSize}
    '';
  };
}
