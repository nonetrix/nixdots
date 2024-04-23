{
  pkgs,
  lib,
  inputs,
  ...
}: let
  global = import ../global-var.nix;
  spicePkgs = inputs.spicetify-nix.packages.${pkgs.system}.default;
in {
  environment.systemPackages = with pkgs; [
    spotify
  ];

  home-manager.users.${global.username} = {...}: {
    programs.spicetify = {
      enable = true;
      theme = spicePkgs.themes.Catppuccin;
      colorScheme = "mocha";

      enabledExtensions = with spicePkgs.extensions; [
      ];
    };
  };
}
