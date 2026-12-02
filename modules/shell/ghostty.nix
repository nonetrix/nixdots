{den, ...}: {
  den.aspects.ghostty.homeManager = {osConfig, ...}: {
    programs.ghostty = {
      enable = true;
      settings = {
        # Stylix sets the font and size. Opacity comes from
        # stylix.opacity.terminal.
        background-blur = osConfig.nixdots.theme.blur;
      };
    };
  };
}
