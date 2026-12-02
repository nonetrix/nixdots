{den, ...}: {
  # DMS replaces barConfigs wholesale from settings.json, so this is the
  # complete bar configuration. systemTray, kanjiLookup, protonVPN, and
  # virtualKeyboard stay in the bar's overflow menu.
  den.aspects.dmsBar.homeManager = {
    programs.dank-material-shell.settings.barConfigs = [
      {
        id = "default";
        name = "Main Bar";
        enabled = true;
        # 0 = top, 1 = bottom, 2 = left, 3 = right.
        position = 0;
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
        attachToScreenEdge = false;
        followInterfaceStyle = true;
        transparency = 1.0;
        surfaceColor = "default";
        surfaceCustomColor = "#6750A4";
        widgetFollowInterfaceStyle = true;
        widgetTransparency = 1.0;
        squareCorners = false;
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
}
