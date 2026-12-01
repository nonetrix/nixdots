{pkgs, ...}: let
  global = import ../global-var.nix;
in {
  nixpkgs.config.joypixels.acceptLicense = true;

  home-manager.users.${global.username} = {...}: {
    dconf.settings = {
      "org/gnome/desktop/interface" = {
        font-antialiasing = "rgba";
        font-hinting = "slight";
      };
    };
  };

  fonts = {
    packages = with pkgs; [
      noto-fonts
      noto-fonts-cjk-sans # Chinese, Japanese, Korean fonts
      noto-fonts-cjk-serif
      joypixels # Oh no a propritery font, anways...
      nerd-fonts.jetbrains-mono # Nerdfonts adds nice symbols
      ubuntu-classic
      liberation_ttf
    ];

    # Should help some aplications find fonts
    fontDir.enable = true;
    fontconfig.hinting.style = "slight";
    fontconfig.subpixel.rgba = "rgb";
  };
}
