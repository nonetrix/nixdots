{...}: let
  global = import ../global-var.nix;
in {
  home-manager.users.${global.username} = {
    # Indexed file search for the launcher.
    programs.dsearch = {
      enable = true;
      config = {
        index_paths = [{
          path = "/home/${global.username}";
          max_depth = 6;
          # Include dotfiles (.config, etc.) so config files like hyprland.lua
          # are searchable; the default excludes still skip VCS/cache dirs.
          exclude_hidden = false;
          extract_exif = true;
          merge_default_exclude_dirs = true;
          exclude_dirs = [
            "node_modules" "target" "dist" "build" "vendor"
            "/^\\.local$/" "/^\\.gnupg$/" "/^\\.ssh$/"
          ];
        }];
      };
    };
  };
}
