{den, ...}: {
  den.aspects.strata.homeManager = {pkgs, ...}: let
    # No Nix package exists and every release asset is named after its version,
    # so the newest release is installed on first run and from then on kept
    # current by `strata update`.
    strata = pkgs.buildFHSEnv {
      name = "strata";

      targetPkgs = pkgs':
        with pkgs'; [
          # The engine links these from the system; its ROCm runtime is bundled.
          gcc-unwrapped.lib
          zlib
          libxcb
          libXau
          # The installer names the card with lspci and fetches with curl.
          pciutils
          curl
          cacert
          gnutar
          coreutils
        ];

      # The Terminal and the engine it downloads want a /lib64 loader, and the
      # engine only arrives at run time, so it cannot be patched on the way in.
      runScript = pkgs.writeShellScript "strata" ''
        set -eu

        data="''${XDG_DATA_HOME:-$HOME/.local/share}/strata"
        terminal="$data/terminal/current/bin/strata"

        if [ ! -x "$terminal" ]; then
          echo "strata: installing the newest release under $data" >&2
          ${pkgs.curl}/bin/curl -fsSL \
            https://github.com/Niko1221/Strata/releases/latest/download/install.sh \
            | SSL_CERT_FILE=${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt \
              STRATA_DATA_DIR="$data" \
              STRATA_BIN_DIR="$data/bin" \
              ${pkgs.bash}/bin/bash || exit 1
        fi

        exec "$terminal" "$@"
      '';
    };
  in {
    home.packages = [strata];
  };
}
