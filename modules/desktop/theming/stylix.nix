{
  den,
  inputs,
  ...
}: {
  den.aspects.stylixTheme.nixos = {pkgs, ...}: {
    imports = [inputs.stylix.nixosModules.stylix];

    nixpkgs.config.joypixels.acceptLicense = true;

    fonts = {
      packages = with pkgs; [
        noto-fonts
        noto-fonts-cjk-sans
        noto-fonts-cjk-serif
        joypixels
        nerd-fonts.jetbrains-mono
        ubuntu-classic
        liberation_ttf
      ];

      fontDir.enable = true;
      fontconfig.hinting.style = "slight";
      fontconfig.subpixel.rgba = "rgb";
    };

    stylix = {
      enable = true;
      polarity = "dark";
      base16Scheme = "${inputs.stylix.inputs.tinted-schemes}/base16/nord.yaml";

      # Stylix releases on its own schedule; this configuration follows
      # nixos-unstable.
      enableReleaseChecks = false;

      # qt6ct owns the Qt theme instead of Stylix's Kvantum target.
      targets.qt.enable = false;

      fonts = {
        # Font sizes in points. Stylix forwards these to Qt, Luciole, Ghostty,
        # and its own targets, so this is the only place to edit them.
        sizes = {
          applications = 12;
          desktop = 10;
          popups = 10;
          terminal = 12;
        };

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

      opacity = {
        desktop = 0.82;
        applications = 0.95;
        terminal = 0.85;
        popups = 0.9;
      };
    };
  };

  den.aspects.stylixTheme.homeManager = {
    dconf.settings."org/gnome/desktop/interface" = {
      font-antialiasing = "rgba";
      font-hinting = "slight";
    };
  };
}
