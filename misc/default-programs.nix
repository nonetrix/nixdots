{pkgs, ...}: let
  global = import ../global-var.nix;
in {
  # TODO: Remove this abomination when there is better way to set default terminal, GNOME devs to blame once again... Sigh
  # Sets default terminal
  environment.systemPackages = with pkgs; [
    xdg-terminal-exec
  ];

  home-manager.users.${global.username} = {...}: {
    home.file.".config/xdg-terminals.list".text = ''
      ghostty.desktop
    '';

    # Sets default apps
    xdg.mimeApps = {
      enable = true;
      defaultApplications = {
        "application/pdf" = ["org.pwmt.zathura.desktop"];
        "text/html" = ["helium.desktop"];
        "x-scheme-handler/https" = ["helium.desktop"];
        "x-scheme-handler/http" = ["helium.desktop"];
        "x-terminal-emulator" = ["ghostty.desktop"];
        "video/mp4" = ["org.kde.haruna.desktop"];
        "video/webm" = ["org.kde.haruna.desktop"];
        "video/avi" = ["org.kde.haruna.desktop"];
        "video/flv" = ["org.kde.haruna.desktop"];
        "video/mov" = ["org.kde.haruna.desktop"];
        "video/m4v" = ["org.kde.haruna.desktop"];
        "audio/mp3" = ["org.kde.haruna.desktop"];
        "audio/opus" = ["org.kde.haruna.desktop"];
        "audio/ogg" = ["org.kde.haruna.desktop"];
        "audio/wav" = ["org.kde.haruna.desktop"];
        "audio/m4a" = ["org.kde.haruna.desktop"];
        "image/png" = ["imv.desktop"];
        "image/jpg" = ["imv.desktop"];
        "image/jpeg" = ["imv.desktop"];
        "image/webp" = ["imv.desktop"];
        "image/avif" = ["imv.desktop"];
        "image/svg" = ["imv.desktop"];
        "image/gif" = ["imv.desktop"];
        "inode/directory" = ["folio.desktop"];
        "text/plain" = ["neovide.desktop"];
        "text/reg" = ["neovide.desktop"];
        "application/zip" = ["org.kde.ark.desktop"];
        "application/x-7z-compressed" = ["org.kde.ark.desktop"];
        "application/x-tar" = ["org.kde.ark.desktop"];
        "application/vnd.rar" = ["org.kde.ark.desktop"];
        "application/x-bzip2" = ["org.kde.ark.desktop"];
        "application/x-bzip" = ["org.kde.ark.desktop"];
      };
    };
  };
}
