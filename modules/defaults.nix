{
  den,
  lib,
  ...
}: {
  # Use the hostName from den.hosts for networking.hostName.
  den.default.includes = [den.batteries.hostname];

  # 26.11 is the current NixOS release and matches the Home Manager branch.
  den.default.nixos = {
    system.stateVersion = lib.mkDefault "26.11";
  };

  den.default.homeManager = {
    home.stateVersion = lib.mkDefault "26.11";

    # nixpkgs tracks nixos-unstable while Home Manager is pinned to 26.11, so
    # its release check would always fail.
    home.enableNixpkgsReleaseCheck = false;
  };
}
