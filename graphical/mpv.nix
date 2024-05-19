{...}: let
  global = import ../global-var.nix;
in {
  home-manager.users.${global.username} = {...}: {
    home.file = {
      "~/.config/mpv/mpv.conf".text = ''
        hwdec=auto
      '';
    };
  };
}
