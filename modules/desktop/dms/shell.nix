{
  den,
  inputs,
  ...
}: {
  den.aspects.dmsShell.homeManager = {
    config,
    osConfig,
    pkgs,
    ...
  }: {
    programs.dank-material-shell = {
      enable = true;

      # uwsm owns the Wayland session.
      systemd.enable = true;

      # Stylix is the only theme source.
      enableDynamicTheming = false;

      # --- Capture and system plugins ---

      # Screenshots, recording, OCR, QR codes, and image export.
      plugins.quickCapture = {
        enable = true;
        src = "${inputs.dms-plugins}/quickCapture";
      };

      # Proton VPN panel and pvpnctl controls.
      plugins.protonVPN = {
        enable = true;
        src = "${inputs.dms-proton-vpn}";
      };

      # On-screen keyboard. The bar pill toggles it and managePluginSettings
      # needs it declared here.
      plugins.virtualKeyboard = {
        enable = true;
        src = "${inputs.sitolam-plugins.packages.${pkgs.stdenv.hostPlatform.system}.virtualkeyboard}";
      };

      # --- Launcher plugins ---

      # GIF search, triggered from spotlight with "gif".
      plugins.dankGifSearch = {
        enable = true;
        src = "${inputs.dux-plugins}/DankGifSearch";
      };

      # Emoji and unicode picker, triggered with ":e".
      plugins.emojiLauncher = {
        enable = true;
        src = "${inputs.dms-emoji-launcher}";
      };

      # Kanji lookup and OCR, triggered with "kj".
      plugins.kanjiLookup = {
        enable = true;
        src = "${inputs.kanji-lookup-dms}";
      };

      # Kaomoji picker.
      plugins.kaomojiPicker = {
        enable = true;
        src = "${inputs.dms-plugins}/kaomojiPicker";
      };

      # Calculator, triggered with "=". Evaluates maths and copies the result.
      plugins.calculator = {
        enable = true;
        src = "${inputs.dms-calculator}";
      };

      # DMS reads enabled state from plugin_settings.json and defaults to
      # disabled when the file is missing.
      managePluginSettings = true;

      settings = {
        blurEnabled = true;

        # Route Bluetooth headset controls through DMS. The backend registers
        # one player with BlueZ and applies its commands to
        # MprisController.activePlayer, so a press hits the same player the bar
        # shows. bluez's mpris-proxy registers every session player separately
        # and cannot follow that selection, which is why it is not enabled.
        bluetoothMprisEnabled = true;

        # Quickshell panel motion: 0 = Standard, 1 = Directional, 2 = Depth,
        # 3 = Fluid. Spring: 0 = Smooth, 1 = Balanced, 2 = Playful.
        motionEffect = 1;
        springBounce = 0;

        useAutoLocation = true;
        useFahrenheit = true;

        clockFormat = "12h";
        showAmPm = true;
        padHours12Hour = false;
        clockDateFormat = "M/d";
        lockDateFormat = "M/d/yyyy";

        launcherPluginVisibility.dankGifSearch.allowWithoutTrigger = false;

        # Indexed files show in the launcher's default "All" tab.
        dankLauncherV2IncludeFilesInAll = true;

        # Keep the launcher translucent over blur, using the same value as
        # other desktop surfaces.
        floatingWindowSyncGlobal = false;
        floatingWindowTransparency = config.stylix.opacity.desktop;

        dockConfigs = [
          {
            id = "dock";
            enabled = false;
          }
        ];
      };
    };

    # User units do not inherit /etc/environment, so pass ydotool's socket
    # path explicitly.
    systemd.user.services.dms.Service.Environment = [
      "YDOTOOL_SOCKET=${osConfig.environment.variables.YDOTOOL_SOCKET}"
    ];
  };
}
