{den, ...}: {
  # The session, its Lua files, and idle handling each live in their own file.
  den.aspects.hyprland.includes = with den.aspects; [
    hyprlandSession
    hyprlandIdle
  ];
}
