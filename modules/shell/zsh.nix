{den, ...}: {
  den.aspects.zsh.nixos = {
    programs.zsh.enable = true;

    environment.variables = {
      MOZ_ENABLE_WAYLAND = "1";
      EDITOR = "nvim";
      MANPAGER = "nvim +Man!";
      NIXOS_OZONE_WL = "1";
      ANKI_WAYLAND = "1";
    };
  };

  den.aspects.zsh.homeManager = {
    pkgs,
    lib,
    ...
  }: {
    programs = {
      starship.enable = true;
      zoxide.enable = true;

      zsh = {
        enable = true;
        history.ignoreDups = true;

        shellAliases = {
          ls = "lsd ";
          cat = "bat -pp ";
          grep = "rg ";
          ".." = "cd ..";
          tp = "trash put";
          radar = "curl https://sirocco.accuweather.com/nx_mosaic_640x480_public/sir/inmasiral_.gif | imv";
          forecast = "curl wttr.in";
          umatrix = "unimatrix";
          gsrun = "gamescope -W 1920 -H 1080 -r 165";
          neovideo = "neovide";
          nano = "tedit";
          nvim = "tedit";
        };

        initContent = lib.mkBefore ''
          fastfetch
          export PATH="$HOME/.local/bin:$PATH"
          zstyle ':completion:*' menu select
        '';

        syntaxHighlighting.enable = true;
        autosuggestion.enable = true;
        enableCompletion = true;

        plugins = [
          {
            name = "zsh-nix-shell";
            file = "share/zsh-nix-shell/nix-shell.plugin.zsh";
            src = pkgs.zsh-nix-shell;
          }
          {
            name = "vi-mode";
            src = pkgs.zsh-vi-mode;
            file = "share/zsh-vi-mode/zsh-vi-mode.plugin.zsh";
          }
        ];
      };
    };
  };
}
