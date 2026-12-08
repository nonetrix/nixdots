{den, ...}: {
  den.aspects.strataTheme.homeManager = {
    config,
    lib,
    ...
  }: let
    colors = config.lib.stylix.colors;
    color = name: "#${colors.${name}}";
  in {
    # Strata reads custom themes from ~/.config/strata/themes and re-reads them
    # when the file changes, so a new Stylix palette reaches open windows on the
    # next rebuild. Strata's own bundled themes are not used: the semantic
    # tokens follow the base16 roles the same way its imported palettes do.
    xdg.configFile."strata/themes/stylix.toml".text = ''
      # Generated from the Stylix palette.
      name = "Stylix"

      background = "${color "base00"}"
      surface = "${color "base01"}"
      text = "${color "base05"}"
      accent = "${color "base0D"}"
      danger = "${color "base08"}"
      muted = "${color "base02"}"
      highlight = "${color "base02"}"
      border = "${color "base03"}"
      dim_text = "${color "base04"}"

      syntax_keyword = "${color "base0E"}"
      syntax_string = "${color "base0B"}"
      syntax_constant = "${color "base09"}"
      syntax_type = "${color "base0A"}"
      syntax_preprocessor = "${color "base0C"}"
    '';

    # Strata rewrites settings.toml whenever a preference changes, so it cannot
    # be a store link. Seed the theme selection once; after that the file
    # belongs to Strata and a theme picked in Settings stays picked.
    home.activation.strataTheme = lib.hm.dag.entryAfter ["writeBoundary"] ''
      settings="$HOME/.config/strata/settings.toml"
      if [ ! -e "$settings" ]; then
        $DRY_RUN_CMD mkdir -p "$HOME/.config/strata"
        $DRY_RUN_CMD printf 'theme = "stylix"\\n' > "$settings"
      fi
    '';
  };
}
