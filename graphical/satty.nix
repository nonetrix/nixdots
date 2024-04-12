{pkgs, ...}: let
  global = import ../global-var.nix;
in {
  home-manager.users.${global.username} = {...}: {
    home.file.".config/satty/config.toml".text = ''
      [general]
      copy-command = "wl-copy"

      [font]
      family = "JetBrainsMono Nerd Font"
      style = "Bold"
    '';
  };
}
