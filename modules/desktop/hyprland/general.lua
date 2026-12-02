-- Session-wide behaviour. The shadow color comes from the Stylix palette.
hl.config({
  general = {
    gaps_in = 5,
    gaps_out = 10,
    border_size = 2
  },
  dwindle = {
    preserve_split = true
  },
  decoration = {
    shadow = {
      enabled = true,
      range = 100,
      render_power = 4,
      scale = 0.9,
      offset = {0, 40}
    },
    rounding = 12,
    -- DMS blurs its layer surfaces through ext-background-effect.
    blur = {
      enabled = true,
      brightness = 0.7
    }
  },
  cursor = {
    inactive_timeout = 5
  },
  input = {
    follow_mouse = 1,
    mouse_refocus = false,
    accel_profile = "flat"
  },
  misc = {
    disable_hyprland_logo = true
  }
})
