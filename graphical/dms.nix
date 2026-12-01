{config, inputs, pkgs, ...}: let
  global = import ../global-var.nix;
in {
  # Quick Capture plugin dependencies (recording, OCR, QR, exports).
  environment.systemPackages = with pkgs; [
    gpu-screen-recorder
    wf-recorder
    ffmpeg
    imagemagick
    img2pdf
    tesseract
    zbar
    procps
    # kanjiLookup dictionary/OCR helpers
    python3
  ];

  # pVPN daemon + pvpnctl, the backend used by the Proton VPN DMS plugin.
  programs.pvpn = {
    enable = true;
    users = [global.username];
  };

  # virtualKeyboard injects real key events through ydotool's system daemon.
  programs.ydotool.enable = true;
  users.users.${global.username}.extraGroups = ["ydotool"];

  # The NUR pvpnd unit lists /etc/pvpn in ReadWritePaths. Without that
  # directory systemd fails to set up the mount namespace (226/NAMESPACE),
  # so create it at activation time.
  environment.etc."pvpn/.keep".text = "";

  home-manager.users.${global.username} = {
    # The module itself is imported through home-manager.sharedModules in flake.nix.
    programs.dank-material-shell = {
      enable = true;

      # uwsm owns the Wayland session; DMS binds its service to
      # wayland.systemd.target (graphical-session.target).
      systemd.enable = true;

      # Stylix is this setup's single source of truth for theming, so leave
      # matugen-based wallpaper theming off to avoid the two fighting.
      enableDynamicTheming = false;

      plugins.quickCapture = {
        enable = true;
        src = "${inputs.dms-plugins}/quickCapture";
      };

      plugins.protonVPN = {
        enable = true;
        # This repo is itself the plugin directory (has plugin.json at root).
        src = "${inputs.dms-proton-vpn}";
      };

      # Launcher plugins (triggered from DMS's spotlight with "gif", ":e", "kj").
      plugins.dankGifSearch = {
        enable = true;
        src = "${inputs.dux-plugins}/DankGifSearch";
      };

      plugins.emojiLauncher = {
        enable = true;
        src = "${inputs.dms-emoji-launcher}";
      };

      plugins.kaomojiPicker = {
        enable = true;
        src = "${inputs.dms-plugins}/kaomojiPicker";
      };

      plugins.kanjiLookup = {
        enable = true;
        # TEMP (local testing): restore the line below to go back to GitHub.
        # src = "${inputs.kanji-lookup-dms}";
        src = /home/noah/Projects/qml/kanji-lookup-dms;
      };

      # On-screen keyboard from sitolam's plugin collection. The bar pill
      # toggles it; with managePluginSettings this must stay declarative.
      plugins.virtualKeyboard = {
        enable = true;
        src = "${inputs.sitolam-plugins.packages.${pkgs.stdenv.hostPlatform.system}.virtualkeyboard}";
      };

      # DMS reads each plugin's enabled state from plugin_settings.json and
      # defaults to disabled when that file is missing, so sideloaded plugins
      # must be declared here as well as copied into ~/.config/dms/plugins.
      managePluginSettings = true;

      # Stylix's dank-material-shell target generates DMS's custom theme,
      # fonts and opacities from the same palette used everywhere else, so
      # ~/.config/dms/settings.json is declarative (GUI edits to those keys
      # are read-only). `session` is left unmanaged for normal runtime state.
      settings = {
        # DMS's "Background blur" toggle (Settings → Interface style →
        # Surfaces). It drives the launcher and other shell surfaces via
        # ext-background-effect on Hyprland; Stylix keeps popupTransparency
        # at 0.9 so the blur is actually visible.
        blurEnabled = true;

        # Quickshell/DMS "Panel motion" (Settings → Fonts & motion):
        # 0 = Standard, 1 = Directional, 2 = Depth, 3 = Fluid.
        motionEffect = 1;
        # "Spring" in the same section: 0 = Smooth, 1 = Balanced, 2 = Playful.
        springBounce = 0;

        # Weather: detect location automatically and use US/imperial units
        # (°F, mph).
        useAutoLocation = true;
        useFahrenheit = true;

        # Time & date: 12-hour clock with AM/PM and US month/day dates.
        # firstDayOfWeek is left at the system default (en_US → Sunday).
        clockFormat = "12h";
        showAmPm = true;
        padHours12Hour = false;
        clockDateFormat = "M/d";
        lockDateFormat = "M/d/yyyy";

        # Only contribute launcher results when the query starts with "gif".
        launcherPluginVisibility = {
          dankGifSearch.allowWithoutTrigger = false;
        };

        # Show indexed file results (dsearch) in the launcher's default "All"
        # tab, so file search works without a trigger or switching to Files.
        dankLauncherV2IncludeFilesInAll = true;

        # The launcher is a DMS floating window. Decouple floating-window
        # opacity from the global popups value and reuse the shared desktop
        # opacity from theming.nix so it renders translucent over the blur.
        floatingWindowSyncGlobal = false;
        floatingWindowTransparency = config.stylix.opacity.desktop;

        # DMS ships with a dock enabled by default; turn it off.
        dockConfigs = [
          {
            id = "dock";
            enabled = false;
          }
        ];

        # barConfigs is replaced wholesale from settings.json, so this is the
        # full default bar config. The workspace switcher only shows occupied
        # workspaces, and systemTray/kanjiLookup/protonVPN/virtualKeyboard are
        # pinned into the bar's native overflow dropdown.
        barConfigs = [
          {
            id = "default";
            name = "Main Bar";
            enabled = true;
            # Bar edge: 0 = top, 1 = bottom, 2 = left, 3 = right.
            position = 1;
            screenPreferences = ["all"];
            showOnLastDisplay = true;
            leftWidgets = [
              "launcherButton"
              {
                id = "workspaceSwitcher";
                showOccupiedWorkspacesOnly = true;
              }
              "focusedWindow"
            ];
            centerWidgets = ["music" "clock" "weather"];
            rightWidgets = [
              # overflowMode = "always" keeps these in the bar's own overflow
              # dropdown (the arrow button), expanded on click.
              {
                id = "systemTray";
                overflowMode = "always";
              }
              {
                id = "kanjiLookup";
                overflowMode = "always";
              }
              {
                id = "protonVPN";
                overflowMode = "always";
              }
              {
                id = "virtualKeyboard";
                overflowMode = "always";
              }
              "clipboard"
              {
                id = "sysmon";
                enabled = true;
                metrics = [
                  {
                    device = "cpu";
                    vals = ["usage"];
                  }
                  {
                    device = "memory";
                    vals = ["used"];
                  }
                ];
                separator = "separate";
              }
              "notificationButton"
              "battery"
              "controlCenterButton"
            ];
            spacing = 4;
            innerPadding = 2;
            barInsetPadding = -1;
            barLengthPadding = 0;
            barLengthMode = "full";
            barLengthPercent = 80;
            bottomGap = 0;
            # Flush against the screen edge: removes the outer "Floating" gap
            # (Placement → Flush) while keeping the inner inset padding above.
            attachToScreenEdge = true;
            followInterfaceStyle = true;
            transparency = 1.0;
            surfaceColor = "default";
            surfaceCustomColor = "#6750A4";
            widgetFollowInterfaceStyle = true;
            widgetTransparency = 1.0;
            # Corner style: square instead of rounded, for a Windows-like bar.
            squareCorners = true;
            noBackground = false;
            widgetStyle = "pills";
            maximizeWidgetIcons = false;
            maximizeWidgetText = false;
            widgetPadding = 8;
            batteryColorMode = "theme";
            gothCornersEnabled = false;
            gothCornerRadiusOverride = false;
            gothCornerRadiusValue = 12;
            connectedPopouts = false;
            borderEnabled = false;
            borderColor = "surfaceText";
            borderOpacity = 1.0;
            borderThickness = 1;
            widgetOutlineEnabled = false;
            widgetOutlineColor = "primary";
            widgetOutlineOpacity = 1.0;
            widgetOutlineThickness = 1;
            fontScale = 1.0;
            iconScale = 1.0;
            autoHide = false;
            autoHideStrict = false;
            autoHideDelay = 250;
            showOnWindowsOpen = false;
            openOnOverview = false;
            visible = true;
            popupGapsAuto = true;
            popupGapsManual = 4;
            maximizeDetection = true;
            useOverlayLayer = false;
            hideOnFullscreen = false;
            scrollEnabled = true;
            scrollXBehavior = "focusWindow";
            scrollYBehavior = "workspace";
            scrollBrightnessStep = 5;
            scrollExtendToEdge = true;
            avoidNotch = true;
            middleClickAction = "none";
            rightClickAction = "edit-widgets";
            clickActionFollowMouse = false;
            shadowIntensity = 0;
            shadowOpacity = 60;
            shadowColorMode = "default";
            shadowCustomColor = "#000000";
            shadowDirectionMode = "inherit";
            shadowDirection = "top";
            clickThrough = false;
            hoverPopouts = false;
            hoverPopoutDelay = 150;
          }
        ];
      };
    };

    # ydotoold is a system service with a non-default socket path. User units
    # don't inherit /etc/environment, so give DMS the socket explicitly; the
    # DMS module contributes its own Environment entries.
    systemd.user.services.dms.Service.Environment = [
      "YDOTOOL_SOCKET=${config.environment.variables.YDOTOOL_SOCKET}"
    ];
  };
}
