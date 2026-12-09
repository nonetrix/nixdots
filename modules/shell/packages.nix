{den, ...}: {
  den.aspects.packages.homeManager = {pkgs, ...}: {
    home.packages = with pkgs; [
      zip
      unzip
      skim
      tree
      wget
      git
      gh
      playerctl
      cava
      killall
      xdg-user-dirs
      usbutils
      fastfetch
      unimatrix
      lsd
      ripgrep
      distrobox
      ani-cli
      udisks
      trashy
      alejandra
      opencode
      deepseek-harness
      wl-clipboard
      bc
      ncdu
      tor
      hexyl
      yt-dlp
      ffmpeg
      git-lfs
      android-tools
      p7zip
      libnotify
      imagemagick
      xdg-utils
      kbd
      unrar-wrapper
      gnupg
      bluetuith
      ddcutil
      nvtop

      # CLI helpers.
      curl
      jq
    ];

    # The module, rather than the bare package, so bat picks up its config.
    programs.bat.enable = true;
  };
}
