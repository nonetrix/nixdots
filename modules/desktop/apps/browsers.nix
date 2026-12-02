{den, ...}: {
  den.aspects.browserApps.homeManager = {pkgs, ...}: {
    home.packages = with pkgs; [
      nur.repos.bandithedoge.helium-bin
      tor-browser
      ladybird
    ];
  };
}
