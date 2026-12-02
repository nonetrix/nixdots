hl.on("hyprland.start", function()
  -- DMS starts through its systemd user service and provides the polkit
  -- authentication agent, so no standalone agent is needed here.
  hl.exec_cmd("fcitx5")
  hl.exec_cmd("@PW_PLAY@ --volume=1.5 @START_SOUND@")
end)
