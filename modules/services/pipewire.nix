{
  den,
  inputs,
  ...
}: {
  den.aspects.pipewire.nixos = {
    imports = [inputs.nix-gaming.nixosModules.pipewireLowLatency];

    security.rtkit.enable = true;

    services.pipewire = {
      enable = true;
      lowLatency.enable = true;
      pulse.enable = true;
      alsa = {
        enable = true;
        support32Bit = true;
      };
    };
  };
}
