{config, ...}: let
  global = import ../global-var.nix;
in {
  home-manager.users.${global.username} = {
    programs.ghostty = {
      enable = true;
      settings = {
        font-size = 12;
        # Opacity comes from stylix.opacity.terminal, blur from theming.nix.
        background-blur = config.nixdots.theme.blur;
      };
    };
  };
}
