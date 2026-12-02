{den, ...}: {
  den.aspects.spotify.homeManager = {
    # The Gerg-L module adds the patched Spotify package to home.packages.
    # Stylix's spicetify target applies the color scheme.
    programs.spicetify.enable = true;
  };
}
