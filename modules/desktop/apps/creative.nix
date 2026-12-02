{den, ...}: {
  den.aspects.creativeApps.homeManager = {pkgs, ...}: {
    home.packages = with pkgs; [
      # Raster, vector, and 3D.
      gimp
      inkscape
      krita
      blender

      # Video and audio.
      kdePackages.kdenlive
      obs-studio
      audacity

      # Photography.
      darktable
    ];
  };
}
