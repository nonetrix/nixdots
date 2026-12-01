{inputs, pkgs, lib, ...}: let
  # Shared theme values. Stylix owns GTK/Qt/app theming; DMS uses its own
  # internal theme (Stylix's dank-material-shell target supplies its colors,
  # fonts and opacities).
  theme = {
    blur = {
      enabled = true;
    };
    opacity = {
      desktop = 0.82;
      applications = 0.95;
      terminal = 0.85;
      popups = 0.9;
    };
  };
in {
  options.nixdots.theme.blur = lib.mkOption {
    type = lib.types.bool;
    default = theme.blur.enabled;
    description = "Whether applications blur their backgrounds.";
  };

  config = {
    nixdots.theme.blur = theme.blur.enabled;

    # Stylix replaces the hand-rolled GTK/Qt/Kvantum theming. Valua is a
    # base16 scheme shipped with Stylix's tinted-theming input. Qt is themed by
    # graphical/qt.nix (KDE-patched qt6ct + a generated .colors scheme), not by
    # Stylix's Kvantum-based Qt target.
    stylix = {
      enable = true;
      # Force dark variants; "either" lets Stylix's contrast heuristic flip
      # the whole desktop between light and dark on its own.
      polarity = "dark";
      base16Scheme = "${inputs.stylix.inputs.tinted-schemes}/base16/nord.yaml";
      # Stylix tracks its own release; this config deliberately follows nixos-unstable.
      enableReleaseChecks = false;
      fonts = {
        sansSerif = {
          name = "Noto Sans";
          package = pkgs.noto-fonts;
        };
        monospace = {
          name = "JetBrainsMono Nerd Font";
          package = pkgs.nerd-fonts.jetbrains-mono;
        };
        emoji = {
          name = "JoyPixels";
          package = pkgs.joypixels;
        };
      };
      icons = {
        enable = true;
        package = pkgs.kdePackages.breeze-icons;
        dark = "breeze-dark";
        light = "breeze";
      };
      cursor = {
        name = "breeze_cursors";
        package = pkgs.kdePackages.breeze;
        size = 24;
      };
      opacity = theme.opacity;
    };
  };
}
