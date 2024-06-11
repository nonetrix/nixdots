{...}: let
  global = import ../global-var.nix;
in {
  home-manager.users.${global.username} = {...}: {
    programs.mpv = {
      enable = true;
      bindings = {
        F11 = "cycle fullscreen";
        F2 = "screenshot";
      };
      config = {
        hwdec = "auto";
      };
    };
  };
}
