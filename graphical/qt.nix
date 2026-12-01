{config, lib, pkgs, ...}: let
  global = import ../global-var.nix;

  # Upstream kdePackages.qt6ct has no KDE integration, so Qt apps ignore KDE
  # colour schemes. This is the AUR "qt6ct-kde" patch (ilya-fedin's NUR repo):
  # it links against KConfig/KColorScheme/KIconThemes and loads a .colors file
  # through KColorScheme instead of only qt6ct's own palette keys.
  qt6ct-kde = pkgs.kdePackages.qt6ct.overrideAttrs (old: {
    buildInputs =
      (old.buildInputs or [])
      ++ (with pkgs.kdePackages; [
        qtdeclarative
        kconfig
        kcolorscheme
        kiconthemes
      ]);
    patches =
      (old.patches or [])
      ++ [
        (pkgs.fetchpatch {
          url = "https://raw.githubusercontent.com/ilya-fedin/nur-repository/master/pkgs/qt6ct/qt6ct-shenanigans.patch";
          hash = "sha256-uqsrcUrUkN46Eu3V1OwPYiPt7QNNZqaUmJ50a4bR9CA=";
        })
      ];
  });

  colors = config.lib.stylix.colors;

  # KDE colour schemes store colours as decimal "r,g,b" triples.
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

  # Same mapping Stylix's own KDE target uses, written as a .colors file that
  # qt6ct loads directly.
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
  # Stylix themes Qt by generating a Kvantum theme; replacing it with qt6ct
  # means its Qt target has to go, or it reinstalls and re-selects Kvantum.
  stylix.targets.qt.enable = false;

  home-manager.users.${global.username} = {config, ...}: {
    stylix.targets.qt.enable = false;

    qt = {
      enable = true;
      platformTheme = {
        name = "qt6ct";
        package = [qt6ct-kde];
      };
      style = {
        name = "Breeze";
        package = [pkgs.kdePackages.breeze];
      };
      qt6ctSettings = {
        Appearance = {
          # The patched loader only reads the scheme path when custom_palette
          # is on; colours come from the KDE scheme, not from these keys.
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
