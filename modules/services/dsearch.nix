{den, ...}: {
  den.aspects.dsearch.homeManager = {config, ...}: {
    # Indexed file search for the launcher.
    programs.dsearch = {
      enable = true;
      config.index_paths = [
        {
          path = config.home.homeDirectory;
          max_depth = 6;
          # Include dotfiles so files like hyprland.lua are searchable. The
          # default excludes still skip VCS and cache directories.
          exclude_hidden = false;
          extract_exif = true;
          merge_default_exclude_dirs = true;
          exclude_dirs = [
            "node_modules"
            "target"
            "dist"
            "build"
            "vendor"
            "/^\\.local$/"
            "/^\\.gnupg$/"
            "/^\\.ssh$/"
          ];
        }
      ];
    };
  };
}
