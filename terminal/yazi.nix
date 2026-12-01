{...}: let
  global = import ../global-var.nix;
in {
  home-manager.users.${global.username} = {
    # Colors come from Stylix; only custom keymaps are kept here.
    programs.yazi = {
      enable = true;
      keymap = {
        manager.append_keymap = [
          {
            run = "shell --confirm 'ripdrag \"$@\"'";
            on = ["g" "r"];
          }
        ];
      };
    };
  };
}
