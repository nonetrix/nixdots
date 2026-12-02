{den, ...}: {
  den.aspects.podman.nixos = {
    virtualisation.containers.enable = true;

    virtualisation.podman = {
      enable = true;
      # Provide a docker command for tools that still call it.
      dockerCompat = true;
      # Resolve container names on the default network.
      defaultNetwork.settings.dns_enabled = true;
    };
  };
}
