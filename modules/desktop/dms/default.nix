{den, ...}: {
  # System side, the bar layout, and shell settings each have their own file.
  den.aspects.dms.includes = with den.aspects; [
    dmsSystem
    dmsBar
    dmsShell
  ];
}
