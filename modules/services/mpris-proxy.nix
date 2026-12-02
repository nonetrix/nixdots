{den, ...}: {
  # bluez ships mpris-proxy.service and hardware.bluetooth adds it to
  # systemd.packages, so only enablement belongs here. This is what turns
  # AirPods stem presses into MPRIS actions; PipeWire's dummy AVRCP player
  # only mirrors playback status and drops Next and Previous.
  den.aspects.mprisProxy.nixos = {
    systemd.user.services.mpris-proxy.wantedBy = ["default.target"];
  };
}
