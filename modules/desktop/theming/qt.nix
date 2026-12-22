{den, ...}: {
  den.aspects.qtTheme.homeManager = {
    config,
    lib,
    pkgs,
    ...
  }: let
    colors = config.lib.stylix.colors;

    # KDE color schemes store colors as decimal "r,g,b" triples.
    triple = name: lib.concatStringsSep "," (map (c: colors."${name}-rgb-${c}") ["r" "g" "b"]);

    base = {
      BackgroundNormal = triple "base00";
      BackgroundAlternate = triple "base01";
      DecorationFocus = triple "base0D";
      DecorationHover = triple "base0D";
      ForegroundNormal = triple "base05";
      ForegroundActive = triple "base05";
      ForegroundInactive = triple "base05";
      ForegroundLink = triple "base05";
      ForegroundVisited = triple "base05";
      ForegroundNegative = triple "base08";
      ForegroundNeutral = triple "base0D";
      ForegroundPositive = triple "base0B";
    };

    effects = {
      ColorEffect = 0;
      ColorAmount = 0;
      ContrastEffect = 1;
      ContrastAmount = 0.5;
      IntensityEffect = 0;
      IntensityAmount = 0;
    };

    colorscheme = {
      General = {
        ColorScheme = "Stylix";
        Name = colors.scheme;
      };
      "ColorEffects:Disabled" = effects;
      "ColorEffects:Inactive" = effects;
      "Colors:Window" = base;
      "Colors:View" = base;
      "Colors:Button" = base;
      "Colors:Tooltip" = base;
      "Colors:Complementary" = base;
      "Colors:Selection" =
        base
        // {
          BackgroundNormal = triple "base0D";
          BackgroundAlternate = triple "base0D";
          ForegroundNormal = triple "base00";
          ForegroundActive = triple "base00";
          ForegroundInactive = triple "base00";
          ForegroundLink = triple "base00";
          ForegroundVisited = triple "base00";
        };
      WM = {
        activeBackground = triple "base00";
        activeBlend = triple "base0A";
        activeForeground = triple "base05";
        inactiveBackground = triple "base00";
        inactiveBlend = triple "base03";
        inactiveForeground = triple "base05";
      };
    };

    iconTheme = config.stylix.icons.dark;
    fontSize = toString config.stylix.fonts.sizes.applications;
  in {
    stylix.targets.qt.enable = false;

    qt = {
      enable = true;
      platformTheme = {
        name = "qt6ct";
        # NUR's qt6ct already carries the KDE patches (reads a .colors file
        # through KColorScheme); nixpkgs' qt6ct does not.
        package = [pkgs.nur.repos.ilya-fedin.qt6ct];
      };
      style = {
        name = "Breeze";
        package = [pkgs.kdePackages.breeze];
      };
      qt6ctSettings = {
        Appearance = {
          # The patched loader reads color_scheme_path only when
          # custom_palette is on.
          custom_palette = true;
          color_scheme_path = "${config.home.homeDirectory}/.local/share/color-schemes/Stylix.colors";
          icon_theme = iconTheme;
          standard_dialogs = "default";
          style = "Breeze";
        };
        Fonts = {
          general = ''"${config.stylix.fonts.sansSerif.name},${fontSize}"'';
          fixed = ''"${config.stylix.fonts.monospace.name},${fontSize}"'';
        };
      };
    };

    xdg.dataFile."color-schemes/Stylix.colors".text = lib.generators.toINI {} colorscheme;
  };
}
