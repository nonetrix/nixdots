{den, ...}: {
  den.aspects.strata.homeManager = {pkgs, ...}: let
    # Strata publishes the Terminal as an archive that carries its own Python
    # and packages, so the release is pinned here rather than in the flake.
    # Bump both numbers and the hash together; `sha256-from-url` prints a new
    # hash from the release URL.
    release = "0.2.26";
    control = "0.1.74";

    terminal = pkgs.stdenvNoCC.mkDerivation {
      pname = "strata-terminal";
      version = control;

      src = pkgs.fetchurl {
        url = "https://github.com/Niko1221/Strata/releases/download/v${release}/strata-control-${control}-linux-x86_64.tar.gz";
        hash = "sha256-TMq2VPH7G9QzieKZ/isAc9s+FPO+IKorbRLaPTnZx1I=";
      };

      # The archive already holds a relocatable interpreter, so there is
      # nothing to build or patch; keep the tree exactly as released. It has
      # no top-level folder of its own, which the default unpacker rejects.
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

    # The Terminal and the engine it downloads are ordinary Linux builds: they
    # want a /lib64 loader, and the engine arrives only after this package is
    # built, so it cannot be patched here. An FHS environment gives them that
    # layout, and it binds /dev unchanged, so the card stays reachable.
    strata = pkgs.buildFHSEnv {
      name = "strata";

      targetPkgs = pkgs':
        with pkgs'; [
          # The engine links these from the system and bundles its own ROCm
          # runtime, which is why no ROCm package is needed to run it.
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
