{
  inputs,
  pkgs,
  ...
}: let
  # Official flake, ROCm build for the AMD GPU.
  llamaPackage = inputs.llama-cpp.packages.${pkgs.stdenv.hostPlatform.system}.rocm;

  # Private translation: Hy-MT3-7B on the GPU router, loaded on demand.
  translateLarge = pkgs.fetchurl {
    url = "https://huggingface.co/tencent/Hy-MT3-7B-GGUF/resolve/main/Hy-MT3-7B-Q4_K_M.gguf";
    sha256 = "1j8pxdw5idjbvsyn2xz16b4gsyr36x373gjgm3hiarlcj6c512p0";
  };

  bonsai = pkgs.fetchurl {
    url = "https://huggingface.co/prism-ml/Ternary-Bonsai-2.5-27B-GGUF/resolve/main/Ternary-Bonsai-2.5-27B-Q2_0.gguf";
    sha256 = "sha256-hElhccp51NM/tFYSoq/YMD7ElLr5FigQI7fcnLOzufo=";
  };

  # GPU router: chat model plus the private 7B translator.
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

  llmChat = pkgs.writeShellScriptBin "llm-chat" ''
    exec ${llamaPackage}/bin/llama-cli \
      -m ${bonsai} \
      -c 65536 \
      -ngl 999 \
      -fa on \
      --temp 1.0 --top-p 0.95 --top-k 20 --min-p 0 \
      "$@"
  '';
in {
  environment.systemPackages = [
    llamaPackage
    llmChat
  ];

  # GPU router: chat + private translation.
  systemd.services.llama-server = {
    description = "llama.cpp router server";
    after = ["network-online.target"];
    wants = ["network-online.target"];
    wantedBy = ["multi-user.target"];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${llamaPackage}/bin/llama-server --host 127.0.0.1 --port 8080 --models-preset ${presets} --models-max 2 --sleep-idle-seconds 300";
      Restart = "on-failure";
      RestartSec = 5;
      User = "noah";
      Group = "users";
    };
  };
}
