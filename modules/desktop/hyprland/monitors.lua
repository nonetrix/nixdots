-- Displays and input devices for this desktop. A machine with different
-- monitors should override this file in its own host aspect.
hl.monitor({output = "DP-1", mode = "1920x1200", position = "1920x0", scale = 1})
hl.monitor({output = "DP-3", mode = "1920x1080@165", position = "0x0", scale = 1, vrr = 0})

hl.device({name = "wacom-intuos-s-pen"})
