{...}: let
  global = import ../global-var.nix;
in {
  home-manager.users.${global.username} = {...}: {
    programs.newsboat = {
      enable = true;
      urls = [
        {
          # Tries to show news from both political extremes
          url = "https://www.allsides.com/news/rss";
        }
        {
          # Lukesmith blog, will he ever return?
          url = "https://lukesmith.xyz/index.xml";
        }
        {
          # Linux news
          url = "https://www.phoronix.com/rss.php";
        }
        {
          # Gaming news ig
          url = "https://www.dexerto.com/feed";
        }
        {
          # Anime related news
          url = "https://nichegamer.com/feed/";
        }
      ];

      extraConfig = ''
        color listnormal         color15 default
        color listnormal_unread  color2  default
        color listfocus_unread   color2  color0
        color listfocus          default color0
        color background         default default
        color article            default default
        color end-of-text-marker color8  default
        color info               color4  color8
        color hint-separator     default color8
        color hint-description   default color8
        color title              color14 color8

        highlight article "^(Feed|Title|Author|Link|Date): .+" color4 default bold
        highlight article "^(Feed|Title|Author|Link|Date):" color14 default bold

        highlight article "\\((link|image|video)\\)" color8 default
        highlight article "https?://[^ ]+" color4 default
        highlight article "\[[0-9]+\]" color6 default bold
      '';
    };
  };
}
