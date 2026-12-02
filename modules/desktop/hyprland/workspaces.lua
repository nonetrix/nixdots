-- Per-monitor workspaces supplied by hyprsplit. Home Manager adds the Hypr
-- config directory to package.path before requiring these files.
local hs = require("hyprsplit")

hs.config({num_workspaces = 10})
