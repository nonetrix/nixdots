{inputs, ...}: let
  global = import ../global-var.nix;
in {
  programs.hyprland.enable = true;

  home-manager.users.${global.username} = {pkgs, ...}: {
    home.file.".icons/default".source = "${pkgs.catppuccin-cursors.mochaDark}/share/icons/Catppuccin-Mocha-Dark-Cursors";


    wayland.windowManager.hyprland = {
      # Uses package from flake pulling the newest Git version
      package = inputs.hyprland.packages.${pkgs.system}.hyprland;
      enable = true;

      plugins = [
        # This allows for workspaces to be split with multiple monitors, often breaks with Hyprland updates
        inputs.hyprsplit.packages.${pkgs.system}.hyprsplit
        #inputs.Hyprspace.packages.${pkgs.system}.Hyprspace
      ];

      # TODO: Redo comments
      settings = {
        "$mod" = "SUPER";

        bind =
          [
            ", XF86AudioPlay, exec, playerctl play-pause"
            ", XF86AudioNext, exec, playerctl next"
            ", XF86AudioPrev, exec, playerctl previous"
            "CTRL, Print, exec, satty-shot"
            ", Print, exec, hyprshot -m output -o ~/Pictures/Screenshots"
            "$mod, p, exec, wl-copy $(hyprpicker)"
            "$mod, h, movefocus, l"
            "$mod, l, movefocus, r"
            "$mod, k, movefocus, u"
            "$mod, j, movefocus, d"
            "$mod SHIFT, h, movewindow, l"
            "$mod SHIFT, l, movewindow, r"
            "$mod SHIFT, k, movewindow, u"
            "$mod SHIFT, j, movewindow, d"
            "$mod, slash, togglesplit"
            "$mod, mouse_down, split:workspace, e-1"
            "$mod, mouse_up, split:workspace, e+1"
            #"alt, tab, overview:toggle"
            "$mod, t, togglefloating"
            "$mod, c, killactive"
            "$mod, q, exec, shutdown-menu"
            "$mod, B, exec, firefox"
            "$mod, y, exec, kitty -e yazi"
            "alt, f4, exec, hyprctl kill"
            "$mod, Return, exec, kitty"
            "$mod, Space, exec, fuzzel"
            "$mod, E, exec, bemoji -n"
            "$mod, a, exec, kitty -e ollama run mixtral"
            "$mod SHIFT, a, exec, llm-actions"
          ]
          ++ (
            # workspaces
            # binds $mod + [shift +] {1..10} to [move to] workspace {1..10}
            builtins.concatLists (builtins.genList (
                x: let
                  ws = let
                    c = (x + 1) / 10;
                  in
                    builtins.toString (x + 1 - (c * 10));
                in [
                  "$mod, ${ws}, split:workspace, ${toString (x + 1)}"
                  "$mod SHIFT, ${ws}, split:movetoworkspace, ${toString (x + 1)}"
                ]
              )
              10)
          );

        dwindle = {
          preserve_split = true;
        };

        debug = {
          disable_logs = false;
          enable_stdout_logs = true;
        };

        binde = [
          ", XF86AudioRaiseVolume, exec, wpctl set-volume -l 1.4 @DEFAULT_AUDIO_SINK@ 1%+"
          ", XF86AudioLowerVolume, exec, wpctl set-volume -l 1.4 @DEFAULT_AUDIO_SINK@ 1%-"
          "$mod CTRL, l, resizeactive, 10 0"
          "$mod CTRL, h, resizeactive, -10 0"
          "$mod CTRL, k, resizeactive, 0 -10"
          "$mod CTRL, j, resizeactive, 0 10"
        ];

        bindm = [
          "$mod, mouse:272, movewindow"
          "$mod, mouse:273, resizewindow"
        ];

        decoration = {
          rounding = 8;
          blurls = [
            "bar-0"
            "bar-1"
            "launcher"
            "notifications0"
            "notifications1"
            "mpris"
          ];

          blur = {
            enabled = true;
            size = 5;
            passes = 3;
          };
        };

        general = {
          gaps_in = 5;
          gaps_out = 10;
          border_size = 2;
          "col.active_border" = "rgba(74c7ecff)";
          "col.inactive_border" = "rgba(1e1e2eff)";
        };

        input = {
          follow_mouse = 1;
          mouse_refocus = false;
          accel_profile = "flat";
        };

        misc = {
          disable_hyprland_logo = true;
        };

        monitor = [
          "DP-2, 1920x1200, 1920x0, 1"
          "DP-1, 1920x1080@165, 0x0, 1, vrr, 1 "
        ];

        device = {
          name = "wacom-intuos-s-pen";
          #output = "DP-2";
          #transform = 1;
        };

        layerrule = [
          "ignorealpha, bar-0"
          "ignorealpha, bar-1"
          "ignorealpha, notifications0"
          "ignorealpha, notifications1"
          "ignorealpha, mpris"
          "ignorealpha, launcher"
          "noanim,selection"
        ];

        windowrulev2 = [
          "noanim, class:^(com.gabm.satty)$"
          "size 640 360, title:(Picture-in-Picture)"
          "pin, title:^(Picture-in-Picture)$"
          "move 1906 14, title:(Picture-in-Picture)"
          "float, title:^(Picture-in-Picture)$"
        ];

        animation = [
          "workspaces, 1, 5, default, slidevert"
          "windows, 1, 5, default, slide"
          "layers, 1, 5, default, slide"
        ];

        exec-once = [
          "ags"
          "fcitx5"
          "wpaperd"
          "mpv --no-video --volume=150 ${../misc/sound/start/start.wav}"
        ];
      };
    };
  };
}
