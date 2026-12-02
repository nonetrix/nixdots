{den, ...}: {
  den.aspects.scripts.nixos = {pkgs, ...}: let
    mkScript = name: file:
      pkgs.writeTextFile {
        inherit name;
        executable = true;
        destination = "/bin/${name}";
        text = builtins.readFile file;
      };
  in {
    environment.systemPackages = [
      (mkScript "brightness-ctrl" ./brightness-ctrl.sh)
      (mkScript "tedit" ./tedit.sh)
      (mkScript "extract" ./extract.sh)
      (mkScript "sha256-from-url" ./sha256-from-url.sh)
    ];
  };
}
