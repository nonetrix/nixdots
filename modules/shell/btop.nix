{den, ...}: {
  den.aspects.btop.homeManager = {pkgs, ...}: {
    programs.btop = {
      enable = true;
      package = pkgs.btop.override {rocmSupport = true;};
      settings.theme_background = false;
    };
  };
}
