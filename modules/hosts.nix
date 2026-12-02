{
  den,
  lib,
  ...
}: {
  imports = [../hosts/desktop/default.nix];

  den.hosts.x86_64-linux.desktop = {
    hostName = "nixos";
    users.noah = {};
  };

  # Every user gets a Home Manager environment unless it says otherwise.
  den.schema.user.classes = lib.mkDefault ["homeManager"];
}
