local mod = "SUPER"
local terminal = "ghostty"

-- Workspace and split bindings come from hyprsplit.
local hs = require("hyprsplit")

-- Media keys go through DMS so its OSD stays in sync.
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("dms ipc call mpris playPause"))
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("dms ipc call mpris playPause"))
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("dms ipc call mpris next"))
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("dms ipc call mpris previous"))
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("dms ipc call audio increment 3"), {locked = true, repeating = true})
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("dms ipc call audio decrement 3"), {locked = true, repeating = true})
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("dms ipc call audio mute"), {locked = true})

hl.bind(mod .. " + f11", hl.dsp.exec_cmd("brightness-ctrl down"))
hl.bind(mod .. " + f12", hl.dsp.exec_cmd("brightness-ctrl up"))
hl.bind(mod .. " + SHIFT + f12", hl.dsp.exec_cmd("brightness-ctrl full"))
hl.bind("Print", hl.dsp.exec_cmd("dms ipc call quickCapture screenshot region edit"))
hl.bind("CTRL + Print", hl.dsp.exec_cmd("dms ipc call quickCapture screenshot full edit"))
hl.bind(mod .. " + p", hl.dsp.exec_cmd("wl-copy $(hyprpicker)"))

-- Voxtype dictation: hold Super+D and speak, release to transcribe at the
-- cursor. Super+V is already the DMS clipboard, so voxtype takes Super+D.
hl.bind(mod .. " + d", hl.dsp.exec_cmd("voxtype record start"))
hl.bind(mod .. " + d", hl.dsp.exec_cmd("voxtype record stop"), {release = true})

hl.bind(mod .. " + h", hl.dsp.focus({direction = "left"}))
hl.bind(mod .. " + l", hl.dsp.focus({direction = "right"}))
hl.bind(mod .. " + k", hl.dsp.focus({direction = "up"}))
hl.bind(mod .. " + j", hl.dsp.focus({direction = "down"}))
hl.bind(mod .. " + SHIFT + h", hl.dsp.window.move({direction = "left"}))
hl.bind(mod .. " + SHIFT + l", hl.dsp.window.move({direction = "right"}))
hl.bind(mod .. " + SHIFT + k", hl.dsp.window.move({direction = "up"}))
hl.bind(mod .. " + SHIFT + j", hl.dsp.window.move({direction = "down"}))
hl.bind(mod .. " + CTRL + l", hl.dsp.window.resize({x = 10, y = 0, relative = true}), {repeating = true})
hl.bind(mod .. " + CTRL + h", hl.dsp.window.resize({x = -10, y = 0, relative = true}), {repeating = true})
hl.bind(mod .. " + CTRL + k", hl.dsp.window.resize({x = 0, y = -10, relative = true}), {repeating = true})
hl.bind(mod .. " + CTRL + j", hl.dsp.window.resize({x = 0, y = 10, relative = true}), {repeating = true})

hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), {mouse = true})
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), {mouse = true})

-- Split-style workspace cycling on the current monitor.
hl.bind(mod .. " + mouse_up", hs.dsp.focus({workspace = "e-1"}))
hl.bind(mod .. " + mouse_down", hs.dsp.focus({workspace = "e+1"}))

hl.bind(mod .. " + t", hl.dsp.window.float({action = "toggle"}))
hl.bind(mod .. " + f", hl.dsp.window.fullscreen({action = "toggle"}))
hl.bind(mod .. " + c", hl.dsp.window.close())
hl.bind(mod .. " + q", hl.dsp.exec_cmd("dms ipc call powermenu toggle"))
-- Requires services.logind.settings.Login.HandlePowerKey = "ignore"; to be set
hl.bind("XF86PowerOff", hl.dsp.exec_cmd("dms ipc call powermenu toggle"))
hl.bind(mod .. " + B", hl.dsp.exec_cmd("helium"))
hl.bind(mod .. " + y", hl.dsp.exec_cmd(terminal .. " -e yazi"))
hl.bind("Alt_L + F4", hl.dsp.exec_cmd("hyprctl kill"))
hl.bind(mod .. " + Return", hl.dsp.exec_cmd(terminal))

hl.bind(mod .. " + Space", hl.dsp.exec_cmd("dms ipc call spotlight toggle"))
hl.bind(mod .. " + v", hl.dsp.exec_cmd("dms ipc call clipboard toggle"))
hl.bind(mod .. " + n", hl.dsp.exec_cmd("dms ipc call notifications toggle"))
hl.bind(mod .. " + comma", hl.dsp.exec_cmd("dms ipc call settings focusOrToggle"))
hl.bind(mod .. " + m", hl.dsp.exec_cmd("dms ipc call dash toggle media"))
hl.bind(mod .. " + SHIFT + v", hl.dsp.exec_cmd("dms ipc call dash toggle wallpaper"))
hl.bind(mod .. " + SHIFT + c", hl.dsp.exec_cmd("dms ipc call control-center toggle"))
hl.bind(mod .. " + Tab", hl.dsp.exec_cmd("dms ipc call hypr toggleOverview"))
hl.bind(mod .. " + ALT + l", hl.dsp.exec_cmd("dms ipc call lock lock"))
hl.bind("CTRL + ALT + Delete", hl.dsp.exec_cmd("dms ipc call processlist focusOrToggle"))
hl.bind(mod .. " + SHIFT + r", hl.dsp.exec_cmd("bash ~/.config/dms/plugins/kanjiLookup/scripts/trigger.sh"))
hl.bind(mod .. " + a", hl.dsp.exec_cmd(terminal .. " -e llm-chat"))
hl.bind(mod .. " + SHIFT + escape", hl.dsp.exec_cmd("dms ipc call lock lock"))

-- mod + [shift +] {1..10} to [move to] workspace {1..10} on this monitor.
for i = 1, 10 do
  local key = i % 10
  hl.bind(mod .. " + " .. key, hs.dsp.focus({workspace = i}))
  hl.bind(mod .. " + SHIFT + " .. key, hs.dsp.window.move({workspace = i, follow = false}))
end
