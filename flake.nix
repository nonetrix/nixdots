{
  description = "NixOS configuration for an AMD desktop";

  inputs = {
    # --- Configuration frameworks ---

    # Builds hosts, users, and aspects from the module tree.
    den.url = "github:denful/den";
    # Recursively imports every .nix file under modules/.
    import-tree.url = "github:denful/import-tree";

    # --- Package sources ---

    # Package set. This configuration tracks nixos-unstable.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    # User packages and dotfiles.
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Community packages absent from nixpkgs. Supplies Helium and the pvpn module.
    nur.url = "github:nix-community/NUR";
    # Provides the low-latency PipeWire module.
    nix-gaming.url = "github:fufexan/nix-gaming";
    # Signed CachyOS kernel for Easy Anti-Cheat. Master fetches the package
    # from archive.cachyos.org; release points at mirror.cachyos.org, which
    # serves rebuilt files that fail the pinned hashes. Its nixpkgs must not
    # be overridden.
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/master";

    # --- Desktop session and shell ---

    # Wayland compositor, built from git with submodules.
    hyprland.url = "git+https://github.com/hyprwm/Hyprland?submodules=1";
    # Lua workspace and split management for Hyprland.
    hyprsplit = {
      url = "github:shezdy/hyprsplit";
      inputs.hyprland.follows = "hyprland";
    };
    # Cursor tilt/stretch effects and shake to find for Hyprland.
    hypr-dynamic-cursors = {
      url = "github:VirtCode/hypr-dynamic-cursors";
      inputs.hyprland.follows = "hyprland";
    };
    # Dux Modular Shell: bar, launcher, notifications, and lock screen.
    dms = {
      url = "github:duxlabs-dev/dux-shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Quick Capture and kaomoji picker plugins for DMS.
    dms-plugins = {
      url = "github:hthienloc/dms-plugins";
      flake = false;
    };
    # Emoji and unicode launcher plugin for DMS.
    dms-emoji-launcher = {
      url = "github:devnullvoid/dms-emoji-launcher";
      flake = false;
    };
    # Proton VPN panel for DMS.
    dms-proton-vpn = {
      url = "github:JDKamalakar/DMS-Proton_VPN";
      flake = false;
    };
    # Calculator launcher plugin for DMS.
    dms-calculator = {
      url = "github:rochacbruno/DankCalculator";
      flake = false;
    };
    # Launcher plugins for GIF search.
    dux-plugins = {
      url = "github:duxlabs-dev/dux-plugins";
      flake = false;
    };
    # DMS plugin collection. Provides the virtual keyboard.
    sitolam-plugins = {
      url = "github:sitolam/dux-plugins";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Graphical greetd login screen that matches DMS.
    dux-greeter = {
      url = "github:duxlabs-dev/dux-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # --- Theming ---

    # Applies the Nord base16 palette across the desktop.
    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Themes and patches the Spotify client.
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # --- Applications and services ---

    # Easy Anti-Cheat (Epic Online Services) socket and systemd service.
    # Captures the helper Epic's launcher extracts, so nothing is installed by
    # hand. Pairs with the cachyos-eac kernel below.
    easyanticheat-eos = {
      url = "github:nonetrix/eac-services-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Ladybird alpha, built from the latest upstream release tag; the nixpkgs
    # snapshot lags behind. Not following nixpkgs: the binary cache configured
    # in hosts/desktop/default.nix only hits with this input's own pinned
    # nixpkgs, so updating this input moves both together.
    ladybird.url = "github:Tokor0/ladybird-flake";

    # AirPods control and a high-quality AACP microphone that keeps playback
    # on A2DP. Stem track controls stay with the DMS BlueZ bridge, not
    # mpris-proxy.
    pods = {
      url = "github:superultrainc/pods";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Strata file manager: folder handler, FileChooser portal backend, and the
    # "Open file location" service. Unrelated to the Strata Terminal sources
    # below.
    strataFileManager = {
      url = "github:lgse/strata";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Declarative Neovim configuration.
    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # llama.cpp with ROCm for the local model router.
    llama-cpp = {
      url = "github:ggml-org/llama.cpp";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Strata Terminal sources; flake.lock pins the revision.
    strata = {
      url = "github:Niko1221/Strata";
      flake = false;
    };
    # Indexed file search for the launcher.
    dsearch = {
      url = "github:duxlabs-dev/dux-search";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Push-to-talk voice-to-text. The nixpkgs package predates the Cohere
    # engine, so track the upstream flake, whose onnx variant runs Cohere
    # Transcribe on the CPU (no VRAM) and ships a Home Manager module.
    voxtype = {
      url = "github:peteonrails/voxtype/v1.3.1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Kanji lookup and OCR plugin for DMS.
    kanji-lookup-dms = {
      url = "github:nonetrix/kanji-lookup-dms";
      flake = false;
    };
  };

  outputs = inputs: let
    flake =
      (inputs.nixpkgs.lib.evalModules {
        modules = [(inputs.import-tree ./modules)];
        specialArgs = {inherit inputs;};
      }).config.flake;
  in
    flake
    // {
      formatter.x86_64-linux = inputs.nixpkgs.legacyPackages.x86_64-linux.alejandra;
    };
}
