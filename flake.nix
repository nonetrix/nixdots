# flake.nix
{
  inputs = {
    # TODO: Try to move to stable version someday if packages not being packaged are not issue in future
    # Main package repo unstable verrsion
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    nix-gaming.url = "github:fufexan/nix-gaming";

    # Allows for changing user configs
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # A Wayland compositor and its Lua workspace-splitting library
    hyprland.url = "git+https://github.com/hyprwm/Hyprland?submodules=1";
    hyprsplit = {
      url = "github:shezdy/hyprsplit";
      inputs.hyprland.follows = "hyprland";
    };

    # Extra packages not in Nixpkgs
    nur.url = "github:nix-community/NUR";

    # Spotify customization. Stylix's spicetify target is built for this fork.
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Host file for blocking ad websites among other things
    hosts.url = "github:StevenBlack/hosts";

    # Theming, editor and browser
    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # llama.cpp (mainline). services/llama-cpp.nix consumes this.
    llama-cpp = {
      url = "github:ggml-org/llama.cpp";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dsearch = {
      url = "github:duxlabs-dev/dux-search";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Desktop shell (Dux Modular Shell). Master is the unstable/development
    # branch (docs call it the "-git" version); following our nixpkgs avoids
    # pulling in a second copy.
    dms = {
      url = "github:duxlabs-dev/dux-shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # DMS plugin collection (Quick Capture); source only, no flake outputs.
    dms-plugins = {
      url = "github:hthienloc/dms-plugins";
      flake = false;
    };
    # Proton VPN DMS plugin (pVPN CLI backend comes from NUR).
    dms-proton-vpn = {
      url = "github:JDKamalakar/DMS-Proton_VPN";
      flake = false;
    };
    # Launcher plugins: GIF search, emoji/unicode picker.
    dux-plugins = {
      url = "github:duxlabs-dev/dux-plugins";
      flake = false;
    };
    # sitolam's DMS plugins (virtualKeyboard etc.), packaged as source trees.
    sitolam-plugins = {
      url = "github:sitolam/dux-plugins";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dms-emoji-launcher = {
      url = "github:devnullvoid/dms-emoji-launcher";
      flake = false;
    };
    # Ported kanji lookup plugin (user-tested).
    # NOTE: while testing locally, graphical/dms.nix overrides this input with
    # a local path; the input stays declared so flake.lock is not rewritten.
    kanji-lookup-dms = {
      url = "github:nonetrix/kanji-lookup-dms";
      flake = false;
    };
    # Login screen matching DMS (NixOS-only module, needs greetd at system level).
    dux-greeter = {
      url = "github:duxlabs-dev/dux-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    nixpkgs,
    home-manager,
    nur,
    spicetify-nix,
    nix-gaming,
    hosts,
    ...
  } @ inputs: {
    nixosConfigurations = {
      nixos = nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit inputs;
        };
        system = "x86_64-linux";
        modules = [
          ./configuration.nix
          ./theming.nix
          inputs.dux-greeter.nixosModules.default
          inputs.nur.repos.claymorwan.nixosModules.pvpn
          # Allows for home manager to be used
          home-manager.nixosModules.home-manager
          inputs.stylix.nixosModules.stylix
          # TODO: Too dumb to figure out why this can't be seperated into it's own file, whatever...
          hosts.nixosModule
          {
            networking.stevenBlackHosts = {
              enable = true;
              blockFakenews = false;
              blockGambling = true;
              blockPorn = false; # This is bit revealing isn't it..?
              blockSocial = false;
            };
          }
          {
            # With useGlobalPkgs enabled, overlays have to be declared at the
            # NixOS level. Helium comes from NUR (no separate flake needed).
            nixpkgs.overlays = [nur.overlays.default];
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              sharedModules = [
                inputs.spicetify-nix.homeManagerModules.default
                inputs.nixvim.homeModules.nixvim
                inputs.dsearch.homeModules.default
                inputs.dms.homeModules.dank-material-shell
              ];
            };
          }
        ];
      };
    };
  };
}
