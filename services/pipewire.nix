{inputs, ...}: {
  imports = [
    inputs.nix-gaming.nixosModules.pipewireLowLatency
  ];
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    lowLatency.enable = true;
    pulse.enable = true;
    alsa = {
      enable = true;
      support32Bit = true;
    };
    wireplumber.extraConfig."51-bluez-avrcp" = {
      # AirPods otherwise only send play/pause for stem presses; this makes
      # WirePlumber expose a dummy AVRCP player so next/prev come through too.
      "monitor.bluez.properties" = {
        "bluez5.dummy-avrcp-player" = true;
      };
    };
  };
}
