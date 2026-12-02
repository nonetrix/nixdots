{den, ...}: {
  den.aspects.toolApps.homeManager = {pkgs, ...}: {
    home.packages = with pkgs; [
      anki-bin
      zed-editor
      neovide
      godot_4
      ark
      kdePackages.kio-extras
      openrgb
      ripdrag

      # Screenshots, used by the DMS bindings.
      grim
      slurp
      hyprshot
      hyprpicker
    ];
  };
}
