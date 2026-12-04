{
  den,
  inputs,
  lib,
  ...
}: {
  den.aspects.strata.homeManager = {pkgs, ...}: let
    # install-manifest.txt is the one release asset without a version in its
    # name, so it is the flake input and it names the newest Terminal archive.
    manifest = lib.splitString "\n" (builtins.readFile inputs.strata);
    line = lib.head (builtins.filter (l: lib.hasPrefix "linux-x86_64 " l) manifest);
    fields = builtins.filter (f: f != "") (lib.splitString " " line);
    asset = builtins.elemAt fields 2;
    sha256 = builtins.elemAt fields 3;

    terminal = pkgs.stdenvNoCC.mkDerivation {
      pname = "strata-terminal";
      version = builtins.elemAt fields 1;

      src = pkgs.fetchurl {
        url = "https://github.com/Niko1221/Strata/releases/latest/download/${asset}";
        hash = builtins.convertHash {
          hash = sha256;
          hashAlgo = "sha256";
          toHashFormat = "sri";
        };
      };

      # The archive already holds a relocatable interpreter and has no
      # top-level folder of its own.
      unpackPhase = ''
        tar -xzf "$src"
      '';

      dontConfigure = true;
      dontBuild = true;
      installPhase = ''
        mkdir -p $out
        cp -a . $out
      '';
    };

    # The Terminal and the engine it downloads want a /lib64 loader, and the
    # engine only arrives at run time, so it cannot be patched on the way in.
    strata = pkgs.buildFHSEnv {
      name = "strata";

      targetPkgs = pkgs':
        with pkgs'; [
          # The engine links these from the system; its ROCm runtime is bundled.
          gcc-unwrapped.lib
          zlib
          libxcb
          libXau
          # Names the card in `strata launch --plan` and in the feed it picks.
          pciutils
        ];

      runScript = "${terminal}/bin/strata";
    };
  in {
    home.packages = [strata];
  };
}
