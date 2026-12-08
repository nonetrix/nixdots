{
  den,
  inputs,
  ...
}: {
  den.aspects.strata.homeManager = {pkgs, ...}: let
    # `serve` and `bench` need these; every other command is standard library,
    # except the launch screens, which are textual and rich.
    python = pkgs.python312.withPackages (ps:
      with ps; [
        jinja2
        numpy
        pillow
        psutil
        pyyaml
        regex
        requests
        rich
        textual
        tqdm
        truststore
        zstandard
      ]);

    terminal = pkgs.stdenvNoCC.mkDerivation {
      name = "strata-ai";
      src = inputs.strata;

      dontConfigure = true;
      dontBuild = true;

      nativeBuildInputs = [pkgs.makeWrapper];

      # strata.py imports strata_cli and strata_control from its own directory,
      # and finds data/, serve/ and tools/ beside it the same way.
      installPhase = ''
        mkdir -p $out/share/strata $out/bin
        cp -a terminal/. $out/share/strata/
        makeWrapper ${python}/bin/python3 $out/bin/strata-ai \
          --add-flags $out/share/strata/strata.py \
          --set PYTHONNOUSERSITE 1
      '';
    };

    # The engine it downloads wants a /lib64 loader and only arrives at run
    # time, so it cannot be patched on the way in. buildFHSEnv names its
    # launcher after `name`, which keeps this off the `strata` command that the
    # file manager owns.
    strata = pkgs.buildFHSEnv {
      name = "strata-ai";

      targetPkgs = pkgs':
        with pkgs'; [
          # The engine links these from the system; its ROCm runtime is bundled.
          gcc-unwrapped.lib
          zlib
          libxcb
          libXau
          # Names the card in `strata-ai launch --plan` and in the feed it
          # picks.
          pciutils
        ];

      runScript = "${terminal}/bin/strata-ai";
    };
  in {
    home.packages = [strata];
  };
}
