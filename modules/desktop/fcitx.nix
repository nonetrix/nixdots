{
  den,
  inputs,
  ...
}: {
  den.aspects.fcitx.nixos = {pkgs, ...}: {
    i18n.inputMethod = {
      # Japanese, Chinese, and Korean input.
      type = "fcitx5";
      enable = true;

      fcitx5 = {
        # Use the Wayland input method protocol. The module keeps XMODIFIERS
        # for XWayland clients.
        waylandFrontend = true;

        addons = with pkgs; [
          fcitx5-mozc
          # Qt 5+ dropped XIM, so XWayland Qt apps need this module.
          qt6Packages.fcitx5-qt
        ];
      };
    };
  };

  den.aspects.fcitx.homeManager = {
    config,
    lib,
    ...
  }: let
    fcitxTheme = import "${inputs.stylix}/modules/fcitx5/template.nix" {
      colors = config.lib.stylix.colors.withHashtag;
    };

    renderSvg = name:
      config.lib.stylix.colors {
        template = builtins.readFile "${inputs.stylix}/modules/fcitx5/${name}.svg.mustache";
        extension = ".svg";
      };
  in {
    home.sessionVariables = {
      # Qt uses Wayland text-input when available and falls back to the fcitx
      # module for XWayland and clients without text-input support.
      QT_IM_MODULES = "wayland;fcitx";
    };

    # fcitx5 saves its configuration on exit, so manage the user copies
    # directly instead of relying on the read-only system defaults.
    xdg.configFile = {
      "fcitx5/config".text = ''
        [Hotkey/TriggerKeys]
        0=Super+I
      '';
      "fcitx5/profile".text = ''
        [Groups/0]
        Name=Default
        Default Layout=us
        DefaultIM=keyboard-us

        [Groups/0/Items/0]
        Name=keyboard-us

        [Groups/0/Items/1]
        Name=mozc

        [GroupOrder]
        0=Default
      '';
      "fcitx5/conf/classicui.conf".text = ''
        Theme=stylix
        UseDarkTheme=False
        UseAccentColor=False
      '';
    };

    # fcitx5 looks for themes in XDG data directories.
    xdg.dataFile = {
      "fcitx5/themes/stylix/theme.conf".text = lib.generators.toINI {} fcitxTheme;
      "fcitx5/themes/stylix/panel.svg".source = renderSvg "panel";
      "fcitx5/themes/stylix/highlight.svg".source = renderSvg "highlight";
    };
  };
}
