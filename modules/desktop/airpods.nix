{den, ...}: {
  den.aspects.airpods.homeManager = {
    # Battery, listening modes, ear detection, and a 64 kHz microphone that
    # captures over AACP instead of HFP, so recording does not pull playback
    # off A2DP. Stem play/skip stays with DMS's BlueZ bridge
    # (bluetoothMprisEnabled in dms/shell.nix), which follows the active
    # player; do not enable bluez's mpris-proxy alongside it.
    services.pods.enable = true;
  };
}
