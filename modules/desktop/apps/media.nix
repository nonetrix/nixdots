{den, ...}: {
  den.aspects.mediaApps.homeManager = {pkgs, ...}: {
    home.packages = with pkgs; [
      imv
      zathura
      haruna
      lxqt.pavucontrol-qt
      qbittorrent
    ];
  };
}
