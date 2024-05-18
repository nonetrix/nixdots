{
  inputs,
  pkgs,
  config,
  ...
}: let
  global = import ../../global-var.nix;
in {
  services.gvfs.enable = true;
  home-manager.users.${global.username} = {pkgs, ...}: {
    programs.ags = {
      enable = true;
      configDir = ./config;
    };
  };
}
