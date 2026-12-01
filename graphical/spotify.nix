{...}: let
  global = import ../global-var.nix;
in {
  home-manager.users.${global.username} = {
    # The Spicetify module (Gerg-L fork) adds the spiced Spotify package to
    # home.packages; Stylix's spicetify target supplies the Nord/color.ini theme.
    programs.spicetify = {
      enable = true;
    };
  };
}
