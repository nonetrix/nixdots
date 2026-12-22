{
  den,
  inputs,
  ...
}: {
  den.aspects.hyprlandSession.nixos = {pkgs, ...}: {
    programs.hyprland = {
      enable = true;
      package = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland;
      # uwsm owns the session units, environment, and XDG autostart.
      withUWSM = true;
    };

    # Leave the power button to the compositor
    services.logind.settings.Login.HandlePowerKey = "ignore";
  };

  den.aspects.hyprlandSession.homeManager = {pkgs, ...}: let
    hyprsplitLua = inputs.hyprsplit.packages.${pkgs.stdenv.hostPlatform.system}.hyprsplitlua;

    # The startup sound path is a Nix store path, so substitute it into the
    # Lua source instead of hardcoding it.
    autostart =
      builtins.replaceStrings
      ["@PW_PLAY@" "@START_SOUND@"]
      ["${pkgs.pipewire}/bin/pw-play" "${../assets/start.wav}"]
      (builtins.readFile ./autostart.lua);
  in {
    wayland.windowManager.hyprland = {
      enable = true;
      package = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland;
      configType = "lua";

      # uwsm owns the session targets; Home Manager's systemd hook would stop
      # hyprland-session.target and tear the session down.
      systemd.enable = false;

      settings = {};

      # hypr-dynamic-cursors doesn't build against Hyprland 0.57+
      # (g_pHyprRenderer was removed); re-enable when upstream adapts.
      # plugins = [
      #   inputs.hypr-dynamic-cursors.packages.${pkgs.stdenv.hostPlatform.system}.hypr-dynamic-cursors
      # ];

      # Home Manager adds the Hypr config directory to package.path and
      # requires each of these files from the generated hyprland.lua.
      extraLuaFiles = {
        general = ./general.lua;
        monitors = ./monitors.lua;
        rules = ./rules.lua;
        bindings = ./bindings.lua;
        workspaces = ./workspaces.lua;
        autostart.content = autostart;

        # hyprsplit is a Lua library, not a C++ plugin.
        "hyprsplit/init" = {
          autoLoad = false;
          content = builtins.readFile "${hyprsplitLua}/share/hyprsplit/init.lua";
        };
      };
    };
  };
}
