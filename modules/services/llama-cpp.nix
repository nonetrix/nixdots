{
  den,
  inputs,
  ...
}: {
  den.aspects.llamaCpp.nixos = {
    host,
    lib,
    config,
    pkgs,
    ...
  }: let
    # ROCm build for the AMD GPU.
    llamaPackage = inputs.llama-cpp.packages.${pkgs.stdenv.hostPlatform.system}.rocm;

    # The router serves the host's interactive account. This machine declares
    # exactly one user, in modules/hosts.nix.
    interactiveUser = lib.head (lib.attrValues host.users);

    bonsai = pkgs.fetchurl {
      url = "https://huggingface.co/prism-ml/Ternary-Bonsai-2.5-27B-GGUF/resolve/main/Ternary-Bonsai-2.5-27B-Q2_0-mtp.gguf";
      sha256 = "b0f83de8481c3200c529aef5fb495dbfedf2a4a3f017f7a3ea0a69c67be1d306";
    };

    lfm3 = pkgs.fetchurl {
      url = "https://huggingface.co/LiquidAI/LFM3-1.7B-GGUF/resolve/main/LFM3-1.7B-Q8_0.gguf";
      sha256 = "8f6b24182258205e9e01e21f1f24a1f208c1e8115578825d202ce39976af20b6";
    };

    translateLarge = pkgs.fetchurl {
      url = "https://huggingface.co/tencent/Hy-MT3-7B-GGUF/resolve/main/Hy-MT3-7B-Q4_K_M.gguf";
      sha256 = "e08a5098918c6615e1a84fbe714637237bfdc832e17761bdde4bb65878eb17c9";
    };

    presets = pkgs.writeText "llama-models.ini" ''
      version = 1

      [bonsai-2.5-27b]
      model = ${bonsai}
      ctx-size = 65536
      n-gpu-layers = 999
      flash-attn = on
      temp = 1.0
      top-p = 0.95
      top-k = 20
      min-p = 0
      load-on-startup = false

      [LFM3-1.7B]
      model = ${lfm3}
      ctx-size = 262144
      n-gpu-layers = 999
      flash-attn = on
      temp = 1.0
      top-p = 0.95
      top-k = 20
      min-p = 0
      load-on-startup = false

      [hy-mt3-large]
      model = ${translateLarge}
      ctx-size = 8192
      n-gpu-layers = 999
      temp = 0.7
      top-p = 0.6
      top-k = 20
      repeat-penalty = 1.05
      load-on-startup = false
    '';
  in {
    environment.systemPackages = [
      llamaPackage
    ];

    systemd.services.llama-server = {
      description = "llama.cpp router server";
      after = ["network-online.target"];
      wants = ["network-online.target"];
      wantedBy = ["multi-user.target"];
      serviceConfig = {
        Type = "simple";
        ExecStart = "${llamaPackage}/bin/llama-server --host 127.0.0.1 --port 8081 --models-preset ${presets} --models-max 2 --sleep-idle-seconds 300";
        Restart = "on-failure";
        RestartSec = 5;
        User = interactiveUser.userName;
        Group = config.users.users.${interactiveUser.userName}.group;
      };
    };
  };
}
