{den, ...}: {
  den.aspects.bluetooth.nixos = {
    hardware.bluetooth = {
      enable = true;
      powerOnBoot = true;
      # Pods needs this for case battery while disconnected and
      # auto-connect-on-ear.
      settings.General.Experimental = true;
    };
  };
}
