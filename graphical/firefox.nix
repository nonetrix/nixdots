{
  inputs,
  pkgs,
  config,
  ...
}: let
  global = import ../global-var.nix;
in {
  home-manager.users.${global.username} = {pkgs, ...}: {
    programs.firefox = {
      enable = true;
      profiles.noah = {
        isDefault = true;
        extensions = with config.nur.repos.rycee.firefox-addons; [
          ublock-origin
          return-youtube-dislikes
          yomitan
          furiganaize
          stylus
          youtube-shorts-block
          sponsorblock
          control-panel-for-twitter
          violentmonkey
          firefox-color
        ];

        bookmarks = [
          {
            toolbar = true;
            name = "toolbar";
            bookmarks = [
              {
                name = "Linux";
                bookmarks = [
                  {
                    name = "Phoronix";
                    url = "https://www.phoronix.com/";
                  }
                ];
              }
            ];
          }
        ];

        settings = {
          "browser.uiCustomization.state" = builtins.readFile ./firefox-uistate.json;
          "general.autoScroll" = true;
        };

        extraConfig = builtins.readFile (builtins.fetchurl {
          url = "https://raw.githubusercontent.com/yokoffing/Betterfox/main/user.js";
          sha256 = "0rxnpwyw983af6ipdjv002n7k61f1rjs12612dsx16y267rakki5";
        });

        search = {
          force = true;
          engines = {
            "NixOS Wiki" = {
              urls = [{template = "https://nixos.wiki/index.php?search={searchTerms}";}];
              iconUpdateURL = "https://nixos.wiki/favicon.png";
              updateInterval = 24 * 60 * 60 * 1000; # every day
              definedAliases = ["@nw"];
            };
            "Brave" = {
              urls = [{template = "https://search.brave.com/search?q={searchTerms}";}];
              iconUpdateURL = "https://cdn.search.brave.com/serp/v2/_app/immutable/assets/favicon-32x32.B2iBzfXZ.png";
              updateInterval = 24 * 60 * 60 * 1000; # every day
              definedAliases = ["@br"];
            };
          };

          default = "Brave";
        };
      };
    };
  };
}
