{
  den,
  inputs,
  ...
}: {
  # Push-to-talk voice-to-text via Cohere Transcribe, running fully on the
  # CPU through ONNX Runtime so it never touches VRAM. The daemon is driven by
  # Hyprland keybindings (`voxtype record start/stop`); see bindings.lua.
  den.aspects.voxtype.homeManager = {
    pkgs,
    lib,
    ...
  }: let
    system = pkgs.stdenv.hostPlatform.system;

    # The upstream flake's onnx package forgets two system libraries the
    # crate tree links against: oniguruma (the Cohere engine's regex
    # dependency) and sqlite. Add them and re-apply the same wrapper the
    # flake uses: the typing/clipboard tools on PATH ahead of the system's,
    # the meeting-tool fallbacks behind them, and ONNX Runtime via
    # ORT_DYLIB_PATH.
    voxtypePackage = let
      unwrapped = inputs.voxtype.packages.${system}.voxtype-onnx-unwrapped;
      fixed =
        unwrapped.overrideAttrs (old: {
          buildInputs = (old.buildInputs or []) ++ [pkgs.oniguruma pkgs.sqlite];
        });
      runtimeDeps = with pkgs; [
        wtype
        dotool
        wl-clipboard
        ydotool
        xdotool
        xclip
        libnotify
        pciutils
      ];
      meetingRuntimeDeps = with pkgs; [
        ffmpeg-headless
        pulseaudio
        xdg-utils
        bubblewrap
      ];
      baseRuntimeDeps = with pkgs; [
        curl
        which
      ];
    in
      pkgs.symlinkJoin {
        name = "voxtype-onnx-wrapped-${unwrapped.version}";
        paths = [fixed];
        buildInputs = [pkgs.makeWrapper];
        postBuild = ''
          wrapProgram $out/bin/voxtype \
            --prefix PATH : ${pkgs.lib.makeBinPath runtimeDeps} \
            --suffix PATH : ${pkgs.lib.makeBinPath (meetingRuntimeDeps ++ baseRuntimeDeps)} \
            --set ORT_DYLIB_PATH "${pkgs.onnxruntime}/lib/libonnxruntime.so" \
            --prefix LD_LIBRARY_PATH : "${pkgs.onnxruntime}/lib"
        '';
        inherit (unwrapped) meta;
      };

    # Cohere Transcribe quantizations, fetched from the voxtype mirror with
    # the hashes pinned from each model's manifest:
    # https://models.voxtype.io/cohere/<name>/manifest.json
    # fp16 is the highest-accuracy variant and still runs 7-8x realtime on
    # the CPU; q4f16 is the smallest/fastest fallback.
    cohereModelName = "cohere-transcribe-fp16";
    cohereModels = {
      "cohere-transcribe-q4f16" = {
        "encoder_model.onnx" = "sha256-gcM2kZc0jIfygEj80Mw/ooa09jzZUPpSyXVvLqHG7vo=";
        "encoder_model_q4f16.onnx_data" = "sha256-a5ly6vRCoTaJCW/idyL0k/J55xvUxq4Vy2uVNkqms9g=";
        "decoder_model_merged.onnx" = "sha256-TFwamT3HFZIPs9Rr/rNTUObt9YzkdOzWuxUP9YqAVcY=";
        "decoder_model_merged_q4f16.onnx_data" = "sha256-0A3onSs01hOToKNGC+4b9Bju0soNEb5D09sjfhJQNY8=";
        "tokenizer.json" = "sha256-4mPAuhO+DwgDcFsAJ1aQj4TvxudaTCcyMaAcQ3GQiis=";
        "tokenizer_config.json" = "sha256-TI/sBsnhlRgCmds7qjcNAJC+aOxhHK3PVMQyF6MGygU=";
        "config.json" = "sha256-Cc7I+5pE6MJ4sj79K4r78p5WDC6ytcGmtEjYszpmMr8=";
        "generation_config.json" = "sha256-3VdWOeA7JlHC7K1SwaUeYSbSpRZ4DP6F57RRfwW9l1Q=";
        "processor_config.json" = "sha256-s2LblTjGldhL5GIyAl2EiEI71HoPo0EtYBnsMsBhWUA=";
      };
      "cohere-transcribe-fp16" = {
        "encoder_model.onnx" = "sha256-FVBG6CwCK7N6Q8oTwNeDe8D9BGsVLVeNgxL8HhBWfoo=";
        "encoder_model_fp16.onnx_data" = "sha256-fDCf2ErKZodw2/jgNwyjsOUjrJFbNo196ihHAs04R80=";
        "encoder_model_fp16.onnx_data_1" = "sha256-dysrv1D9/CSN+DIzPwbiL8b51BMWq76nK4JSb3KmBQ8=";
        "decoder_model_merged.onnx" = "sha256-iOJyrLe0NuftAcQ8LE1jpdk/HD0yT/9jKbTGU4dDVj8=";
        "decoder_model_merged_fp16.onnx_data" = "sha256-SurT19KgSoQAFpDZkpRbuotFoQgttrCBLD81IYkyPik=";
        "tokenizer.json" = "sha256-4mPAuhO+DwgDcFsAJ1aQj4TvxudaTCcyMaAcQ3GQiis=";
        "tokenizer_config.json" = "sha256-TI/sBsnhlRgCmds7qjcNAJC+aOxhHK3PVMQyF6MGygU=";
        "config.json" = "sha256-Cc7I+5pE6MJ4sj79K4r78p5WDC6ytcGmtEjYszpmMr8=";
        "generation_config.json" = "sha256-3VdWOeA7JlHC7K1SwaUeYSbSpRZ4DP6F57RRfwW9l1Q=";
        "processor_config.json" = "sha256-s2LblTjGldhL5GIyAl2EiEI71HoPo0EtYBnsMsBhWUA=";
      };
    };

    # Assemble the model files into one store path the engine can point at.
    cohereModel =
      pkgs.runCommand cohereModelName {}
      (
        ''
          mkdir -p $out
        ''
        + lib.concatStringsSep "\n" (
          lib.mapAttrsToList (name: hash: ''
            cp ${(
              pkgs.fetchurl {
                url = "https://models.voxtype.io/cohere/${cohereModelName}/${name}";
                inherit hash;
              }
            )} "$out/${name}"
          '')
          cohereModels.${cohereModelName}
        )
      );
  in {
    imports = [inputs.voxtype.homeManagerModules.default];

    programs.voxtype = {
      enable = true;

      # The onnx variant carries every ONNX engine, Cohere included, with
      # wtype/dotool/wl-clipboard and ONNX Runtime wired into the wrapper.
      package = voxtypePackage;

      # Daemon as a systemd user service, started with the graphical session.
      service.enable = true;

      # The upstream module's engine enum predates Cohere, but settings is
      # free-form TOML, so the engine and its model section go through here.
      settings = {
        engine = "cohere";
        cohere = {
          model = "${cohereModel}";
          language = "en";
          # Load the model when recording starts instead of preloading it
          # at daemon start: the fp16 model is ~8 GB resident, so without
          # this the daemon holds that much RAM from login. Loading runs
          # in the background while audio captures, and the model is
          # dropped after transcription, leaving just the idle daemon.
          on_demand_loading = true;
        };
        # The built-in evdev hotkey would need input-group membership, which
        # lets every program read every keystroke. Hyprland drives the daemon
        # with Super+D instead.
        hotkey.enabled = false;
      };
    };
  };
}