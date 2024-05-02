# flake.nix
{
  inputs = {
    # TODO: Try to move to stable version someday if packages not being packaged are not issue in future
    # Main package repo unstable verrsion
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Allows for changing user configs
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # A Wayland compositor
    hyprland.url = "github:hyprwm/Hyprland/d20ee312108d0e7879011cfffa3a83d06e48d29e";

    # Allows for workspaces to be split across monitors like DWM
    hyprsplit = {
      url = "github:shezdy/hyprsplit/ed317e19a8a4e46b339b2d28d1380b5ad1c24eaf";
      inputs.hyprland.follows = "hyprland";
    };

    # Extra packages not in Nixpkgs
    nur.url = "github:nix-community/NUR";

    # Spotify customization
    spicetify-nix.url = "github:MichaelPachec0/spicetify-nix";

    # Host file for blocking ad websites among other things
    hosts.url = "github:StevenBlack/hosts";
  };

  outputs = {
    nixpkgs,
    home-manager,
    nur,
    spicetify-nix,
    hosts,
    ...
  } @ inputs: let
    system = "x86_64-linux";
  in {
    nixosConfigurations = {
      nixos = nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit inputs;
        };
        system = "x86_64-linux";
        modules = [
          ./configuration.nix
          # Allows for home manager to be used
          nur.nixosModules.nur
          home-manager.nixosModules.home-manager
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
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              sharedModules = [nur.hmModules.nur spicetify-nix.homeManagerModule];
            };
          }
        ];
      };
    };
  };
}
