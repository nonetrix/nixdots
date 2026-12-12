{
  den,
  inputs,
  ...
}: {
  den.aspects.browserApps.homeManager = {pkgs, ...}: let
    ladybird = inputs.ladybird.packages.${pkgs.stdenv.hostPlatform.system}.default;
  in {
    home.packages = with pkgs; [
      nur.repos.bandithedoge.helium-bin
      tor-browser
      ladybird
    ];
  };
}
