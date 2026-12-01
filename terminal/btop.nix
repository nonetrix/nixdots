{pkgs, ...}: let
  global = import ../global-var.nix;
in {
  home-manager.users.${global.username} = {
    programs.btop = {
      package = pkgs.btop.override {
        rocmSupport = true;
      };

      enable = true;
      # Color theme comes from Stylix.
      settings = {
        theme_background = false;
      };
    };
  };
}
