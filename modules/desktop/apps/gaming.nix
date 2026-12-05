{den, ...}: {
  den.aspects.gaming = {
    includes = [
      (den.batteries.unfree ["steam" "steam-unwrapped"])
      den.aspects.easyanticheat
    ];

    nixos = {pkgs, ...}: {
      # Installs GameMode and applies its PAM limits.
      programs.gamemode.enable = true;

      hardware.steam-hardware.enable = true;

      # Some older Source games need gperftools through LD_PRELOAD.
      nixpkgs.overlays = [
        (_final: prev: {
          steam = prev.steam.override ({extraLibraries ? _pkgs': [], ...}: {
            extraLibraries = pkgs':
              (extraLibraries pkgs')
              ++ [pkgs'.gperftools];
          });
        })
      ];

      environment.systemPackages = [pkgs.steam];
    };

    homeManager = {pkgs, ...}: {
      home.packages = with pkgs; [
        prismlauncher
        gamescope
        mangohud
        heroic
        protonup-qt
        protontricks
      ];
    };
  };
}
