{
  den,
  inputs,
  ...
}: {
  den.aspects.desktop = {
    includes = with den.aspects; [
      # Machine-specific hardware.
      gpuAmd
      kernel
      udev

      # Voice-to-text dictation (Cohere Transcribe on the CPU).
      voxtype

      # Feature groups this machine opts into.
      base
      remote
      containers
      graphical
      applications
      creative
      development
      gaming
      shell
      ai
      search
    ];

    nixos = _: {
      imports = [./hardware-configuration.nix];

      boot.loader = {
        systemd-boot.enable = true;
        efi.canTouchEfiVariables = true;
      };

      networking = {
        networkmanager = {
          enable = true;
          # NextDNS resolvers, preferred over the DNS the router advertises
          # over DHCP.
          insertNameservers = [
            "45.90.28.93"
            "45.90.30.93"
          ];
        };
        firewall = {
          enable = true;
          # SSH is the only service this host exposes.
          allowedTCPPorts = [22];
        };
      };

      time.timeZone = "America/Chicago";

      i18n = {
        defaultLocale = "en_US.UTF-8";
        extraLocaleSettings = {
          LC_ADDRESS = "en_US.UTF-8";
          LC_IDENTIFICATION = "en_US.UTF-8";
          LC_MEASUREMENT = "en_US.UTF-8";
          LC_MONETARY = "en_US.UTF-8";
          LC_NAME = "en_US.UTF-8";
          LC_NUMERIC = "en_US.UTF-8";
          LC_PAPER = "en_US.UTF-8";
          LC_TELEPHONE = "en_US.UTF-8";
          LC_TIME = "en_US.UTF-8";
        };
      };

      nixpkgs.overlays = [inputs.nur.overlays.default];

      # Home Manager uses the system package set so both see the NUR overlay.
      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
      };

      nix = {
        settings = {
          auto-optimise-store = true;
          experimental-features = ["nix-command" "flakes"];
          # Binary caches: lantian for the CachyOS EAC kernel, tokoro for
          # Ladybird. Without them Nix would have to compile both locally.
          substituters = [
            "https://cache.lantian.pub/lantian"
            "https://tokoro.cachix.org"
          ];
          trusted-public-keys = [
            "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
            "tokoro.cachix.org-1:ELJbO4Qp3QtnUmo2TcIKf3bhkF4vzy5OXl2vCOkUK2k="
          ];
        };

        gc = {
          automatic = true;
          dates = "daily";
          options = "--delete-older-than 4d";
        };
      };
    };
  };
}
