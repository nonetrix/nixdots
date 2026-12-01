{...}: let
  global = import ../global-var.nix;
in {
  home-manager.users.${global.username} = {
    # Theme is supplied by Stylix.
    programs.bat.enable = true;
  };
}
