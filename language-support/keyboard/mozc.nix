{config, inputs, lib, pkgs, ...}: let
  global = import ../../global-var.nix;
  fcitxTheme = import "${inputs.stylix}/modules/fcitx5/template.nix" {
    colors = config.lib.stylix.colors.withHashtag;
  };
  renderSvg = name:
    config.lib.stylix.colors {
      template = builtins.readFile "${inputs.stylix}/modules/fcitx5/${name}.svg.mustache";
      extension = ".svg";
    };
in {
  i18n.inputMethod = {
    # Allows for Japanese, Chinese, and Korean input
    type = "fcitx5";
    enable = true;

    fcitx5 = {
      # Makes it use Wayland APIs instead of XOrg ones
      waylandFrontend = true;

      # Super+I toggles input methods instead of the default Ctrl+Space,
      # which gets swallowed by games (e.g. Minecraft).
      settings.globalOptions = {
        "Hotkey/TriggerKeys" = {
          "0" = "Super+I";
        };
      };

      # Declarative fcitx5 profile: mozc is available as a selectable input
      # method without having to add it by hand in the config tool.
      settings.inputMethod = {
        "Groups/0" = {
          Name = "Default";
          "Default Layout" = "us";
          DefaultIM = "keyboard-us";
        };
        "Groups/0/Items/0" = {
          Name = "keyboard-us";
          Layout = "";
        };
        "Groups/0/Items/1" = {
          Name = "mozc";
          Layout = "";
        };
        GroupOrder = {
          "0" = "Default";
        };
      };

      addons = with pkgs; [
        fcitx5-mozc
        fcitx5-gtk # Adds GTK support
        libsForQt5.fcitx5-qt # Adds Qt 5 support
        qt6Packages.fcitx5-qt # Adds Qt 6 support (DMS / Qt apps)
      ];
    };
  };

  # Modern fcitx5 setup: let Qt use the native Wayland text-input protocol,
  # falling back to fcitx only where the compositor/app doesn't support it.
  # QT_IM_MODULES (plural) is the Qt 6.7+ fallback-order variable; setting
  # QT_IM_MODULE would force the old toolkit module everywhere.
  # The textinput warning is a harmless Qt multi-window log quirk.
  home-manager.users.${global.username} = {
    home.sessionVariables = {
      QT_IM_MODULES = "wayland;fcitx";
      QT_LOGGING_RULES = "qt.qpa.wayland.textinput.warning=false";
    };

    # fcitx5 rewrites ~/.config/fcitx5/{config,profile} on exit, which would
    # shadow the declarative /etc/xdg versions. Manage the user copies too so
    # mozc and the Super+I trigger survive restarts.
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

    # fcitx5 looks up themes under XDG data dirs, not the config dir.
    xdg.dataFile = {
      "fcitx5/themes/stylix/theme.conf".text = lib.generators.toINI {} fcitxTheme;
      "fcitx5/themes/stylix/panel.svg".source = renderSvg "panel";
      "fcitx5/themes/stylix/highlight.svg".source = renderSvg "highlight";
    };
  };
}
