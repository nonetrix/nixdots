{
  inputs,
  pkgs,
  ...
}: let
  global = import ../global-var.nix;
  mod = "SUPER";
  terminal = "ghostty";
  hyprsplitLua = inputs.hyprsplit.packages.${pkgs.stdenv.hostPlatform.system}.hyprsplitlua;

  # Hyprland 0.55+ configures itself with Lua. Keep everything in a single
  # generated hyprland.lua instead of the legacy hyprland.conf.
  luaConfig = ''
    local mod = "${mod}"
    local terminal = "${terminal}"

    -- hyprsplit is a Lua library (not a C++ plugin): load it from the config dir.
    local xdg_config_home = os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")
    package.path = xdg_config_home .. "/hypr/?.lua;" .. xdg_config_home .. "/hypr/?/init.lua;" .. package.path
    local hs = require("hyprsplit")
    hs.config({ num_workspaces = 10 })

    -------------------------------------------------- config
    hl.config({
      general = {
        gaps_in = 5,
        gaps_out = 10,
        border_size = 2,
      },
      dwindle = {
        preserve_split = true,
      },
      decoration = {
        shadow = {
          enabled = true,
          range = 100,
          render_power = 4,
          scale = 0.9,
          offset = {0, 40},
          -- color comes from Stylix's palette
        },
        rounding = 12,
        -- DMS blurs its own layer surfaces on modern Hyprland via
        -- ext-background-effect, so no per-namespace blurls are needed.
        blur = {
          enabled = true,
          brightness = 0.7,
        },
      },
      cursor = {
        inactive_timeout = 5,
      },
      input = {
        follow_mouse = 1,
        mouse_refocus = false,
        accel_profile = "flat",
      },
      misc = {
        disable_hyprland_logo = true,
      },
    })

    -------------------------------------------------- monitors / devices
    hl.monitor({ output = "DP-1", mode = "1920x1200", position = "1920x0", scale = 1 })
    hl.monitor({ output = "DP-3", mode = "1920x1080@165", position = "0x0", scale = 1, vrr = 0 })
    hl.device({ name = "wacom-intuos-s-pen" })

    -------------------------------------------------- rules
    -- All DMS layer surfaces use the dms: namespace prefix.
    hl.layer_rule({ match = { namespace = "^dms:.*$" }, ignore_alpha = 0 })
    hl.layer_rule({ match = { namespace = "selection" }, no_anim = true })

    hl.window_rule({ match = { class = "^(com.gabm.satty)$" }, no_anim = true })
    hl.window_rule({ match = { title = "(Picture-in-Picture)" }, size = { 640, 360 } })
    hl.window_rule({ match = { title = "^(Picture-in-Picture)$" }, pin = true })
    hl.window_rule({ match = { title = "^(Picture-in-Picture)$" }, move = { 1906, 14 } })
    hl.window_rule({ match = { title = "^(Picture-in-Picture)$" }, float = true })
    hl.window_rule({ match = { title = "^(Authentication Required)$" }, float = true })
    -- DMS floating windows (settings, notepad, process list, etc.)
    hl.window_rule({ match = { class = "^(dev\\.duxlabs\\.shell)$" }, float = true })


    -------------------------------------------------- keybindings
    -- Media/volume keys go through DMS so its IPC and OSD stay in sync.
    -- AirPods emit the legacy CD key codes (KEY_PLAYCD/KEY_PAUSECD), which
    -- map to XF86AudioPlay/XF86AudioPause. Treat both as play/pause.
    hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("dms ipc call mpris playPause"))
    hl.bind("XF86AudioPause", hl.dsp.exec_cmd("dms ipc call mpris playPause"))
    hl.bind("XF86AudioNext", hl.dsp.exec_cmd("dms ipc call mpris next"))
    hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("dms ipc call mpris previous"))
    hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("dms ipc call audio increment 3"), { locked = true, repeating = true })
    hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("dms ipc call audio decrement 3"), { locked = true, repeating = true })
    hl.bind("XF86AudioMute", hl.dsp.exec_cmd("dms ipc call audio mute"), { locked = true })

    -- Annoyingly my keyboard uses fn + f11 or f12 to control keyboard backlight only if the firmware was open source :/
    hl.bind(mod .. " + f11", hl.dsp.exec_cmd("brightness-ctrl down"))
    hl.bind(mod .. " + f12", hl.dsp.exec_cmd("brightness-ctrl up"))
    hl.bind(mod .. " + SHIFT + f12", hl.dsp.exec_cmd("brightness-ctrl full"))
    -- Screenshots go through DMS Quick Capture (region/full + annotate).
    hl.bind("Print", hl.dsp.exec_cmd("dms ipc call quickCapture screenshot region edit"))
    hl.bind("CTRL + Print", hl.dsp.exec_cmd("dms ipc call quickCapture screenshot full edit"))
    hl.bind(mod .. " + p", hl.dsp.exec_cmd("wl-copy $(hyprpicker)"))

    hl.bind(mod .. " + h", hl.dsp.focus({ direction = "left" }))
    hl.bind(mod .. " + l", hl.dsp.focus({ direction = "right" }))
    hl.bind(mod .. " + k", hl.dsp.focus({ direction = "up" }))
    hl.bind(mod .. " + j", hl.dsp.focus({ direction = "down" }))
    hl.bind(mod .. " + SHIFT + h", hl.dsp.window.move({ direction = "left" }))
    hl.bind(mod .. " + SHIFT + l", hl.dsp.window.move({ direction = "right" }))
    hl.bind(mod .. " + SHIFT + k", hl.dsp.window.move({ direction = "up" }))
    hl.bind(mod .. " + SHIFT + j", hl.dsp.window.move({ direction = "down" }))
    hl.bind(mod .. " + CTRL + l", hl.dsp.window.resize({ x = 10, y = 0, relative = true }), { repeating = true })
    hl.bind(mod .. " + CTRL + h", hl.dsp.window.resize({ x = -10, y = 0, relative = true }), { repeating = true })
    hl.bind(mod .. " + CTRL + k", hl.dsp.window.resize({ x = 0, y = -10, relative = true }), { repeating = true })
    hl.bind(mod .. " + CTRL + j", hl.dsp.window.resize({ x = 0, y = 10, relative = true }), { repeating = true })

    hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
    hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

    -- Split-style workspace cycling on the current monitor (modifier required
    -- so plain scrolling doesn't change workspaces).
    hl.bind(mod .. " + mouse_down", hs.dsp.focus({ workspace = "e-1" }))
    hl.bind(mod .. " + mouse_up", hs.dsp.focus({ workspace = "e+1" }))

    hl.bind(mod .. " + t", hl.dsp.window.float({ action = "toggle" }))
    hl.bind(mod .. " + c", hl.dsp.window.close())
    hl.bind(mod .. " + q", hl.dsp.exec_cmd("shutdown-menu"))
    hl.bind(mod .. " + B", hl.dsp.exec_cmd("helium"))
    hl.bind(mod .. " + y", hl.dsp.exec_cmd(terminal .. " -e yazi"))
    hl.bind("Alt_L + F4", hl.dsp.exec_cmd("hyprctl kill"))
    hl.bind(mod .. " + Return", hl.dsp.exec_cmd(terminal))
    -- Dux Modular Shell (DMS) controls
    hl.bind(mod .. " + Space", hl.dsp.exec_cmd("dms ipc call spotlight toggle"))
    hl.bind(mod .. " + v", hl.dsp.exec_cmd("dms ipc call clipboard toggle"))
    hl.bind(mod .. " + n", hl.dsp.exec_cmd("dms ipc call notifications toggle"))
    hl.bind(mod .. " + comma", hl.dsp.exec_cmd("dms ipc call settings focusOrToggle"))
    hl.bind(mod .. " + m", hl.dsp.exec_cmd("dms ipc call dash toggle media"))
    hl.bind(mod .. " + SHIFT + v", hl.dsp.exec_cmd("dms ipc call dash toggle wallpaper"))
    -- Super+I is reserved for fcitx5 input-method switching.
    hl.bind(mod .. " + SHIFT + c", hl.dsp.exec_cmd("dms ipc call control-center toggle"))
    hl.bind(mod .. " + Tab", hl.dsp.exec_cmd("dms ipc call hypr toggleOverview"))
    hl.bind(mod .. " + ALT + l", hl.dsp.exec_cmd("dms ipc call lock lock"))
    hl.bind("CTRL + ALT + Delete", hl.dsp.exec_cmd("dms ipc call processlist focusOrToggle"))
    -- Kanji Lookup: selection/clipboard or OCR capture (Super+Shift+J is taken
    -- by window-move-down, so use R for "reading").
    hl.bind(mod .. " + SHIFT + r", hl.dsp.exec_cmd("bash ~/.config/dms/plugins/kanjiLookup/scripts/trigger.sh"))
    hl.bind(mod .. " + a", hl.dsp.exec_cmd(terminal .. " -e llm-chat"))
    hl.bind(mod .. " + SHIFT + escape", hl.dsp.exec_cmd("dms ipc call lock lock"))
    hl.bind(mod .. " + SHIFT + a", hl.dsp.exec_cmd("llm-actions"))

    -- $mod + [shift +] {1..10} to [move to] workspace {1..10} on the current monitor
    for i = 1, 10 do
      local key = i % 10
      hl.bind(mod .. " + " .. key, hs.dsp.focus({ workspace = i }))
      hl.bind(mod .. " + SHIFT + " .. key, hs.dsp.window.move({ workspace = i, follow = false }))
    end

    -------------------------------------------------- autostart
    hl.on("hyprland.start", function()
      -- DMS is started by its systemd user service, not here.
      hl.exec_cmd("fcitx5")
      hl.exec_cmd("${pkgs.pipewire}/bin/pw-play --volume=1.5 ${../misc/sound/start/start.wav}")
      hl.exec_cmd("${pkgs.lxqt.lxqt-policykit}/bin/lxqt-policykit-agent")
    end)
  '';
in {
  programs.hyprland = {
    enable = true;
    package = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland;
    # Let uwsm own the Wayland session (units, env, XDG autostart).
    withUWSM = true;
  };

  home-manager.users.${global.username} = {
    services.hypridle = {
      enable = true;
      settings = {
        general = {
          after_sleep_cmd = "hyprctl dispatch dpms on";
          ignore_dbus_inhibit = false;
          lock_cmd = "dms ipc call lock lock";
        };

        listener = [
          {
            timeout = 450;
            on-timeout = "brightness-ctrl set 20";
            on-resume = "brightness-ctrl set 100";
          }
          {
            timeout = 500;
            on-timeout = "dms ipc call lock lock";
          }
        ];
      };
    };

    # Locking is handled by DMS's lock screen, which shares the Dux Greeter
    # aesthetic; hyprlock is no longer installed.

    wayland.windowManager.hyprland = {
      package = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland;
      enable = true;
      configType = "lua";
      # uwsm owns the session targets; Home Manager's hook stops
      # hyprland-session.target, which tears down uwsm's session.
      systemd.enable = false;
      # All settings live in the Lua config below; no hyprlang settings remain.
      settings = {};
      extraLuaFiles = {
        "hyprsplit/init" = {
          autoLoad = false;
          content = builtins.readFile "${hyprsplitLua}/share/hyprsplit/init.lua";
        };
      };
      extraConfig = luaConfig;
    };
  };
}
