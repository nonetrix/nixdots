{den, ...}: {
  den.aspects.hyprlandIdle.homeManager = {
    services.hypridle = {
      enable = true;
      settings = {
        general = {
          after_sleep_cmd = "hyprctl dispatch dpms on";
          ignore_dbus_inhibit = false;
          # Locking uses the DMS lock screen; hyprlock is not installed.
          lock_cmd = "dms ipc call lock lock";
        };

        listener = [
          {
            timeout = 500;
            on-timeout = "dms ipc call lock lock";
          }
        ];
      };
    };
  };
}
