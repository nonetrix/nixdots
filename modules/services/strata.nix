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
      # Upstream's Terminal package (tools/packaging/package_terminal.py) also
      # grafts in engine-side files that are not part of terminal/ in a source
      # checkout: third_party/strata-gguf-py (tools/_paths.py and setup.py's
      # engine_src() look for it in the install root, so the preparation tools
      # fail with "gguf-py was not found" without it) and the Mac-only
      # metal/tools/ the Mac installer runs by path.
      installPhase = ''
        mkdir -p $out/share/strata $out/bin
        cp -a terminal/. $out/share/strata/
        mkdir -p $out/share/strata/third_party
        cp -a engine/third_party/strata-gguf-py $out/share/strata/third_party/
        mkdir -p $out/share/strata/metal/tools
        cp -a engine/metal/tools/metal_repack.py engine/metal/tools/stream_experts.py $out/share/strata/metal/tools/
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
