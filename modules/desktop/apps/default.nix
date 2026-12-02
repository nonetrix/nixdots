{den, ...}: {
  # General applications, grouped by purpose. Creative, gaming, and the
  # default handlers are their own aspects so a host can pick and choose.
  den.aspects.apps.includes = with den.aspects; [
    browserApps
    mediaApps
    toolApps
  ];
}
