-- ~/.config/wezterm/wezterm.lua
-- Entry point. Keep this thin: it just builds the config object and hands it
-- to each module. Every module exposes `apply(config)` which mutates and
-- returns the same table. Order matters a little (platform first, since the
-- others read platform.is_mac / is_windows / is_linux).

local wezterm = require('wezterm')
local config = wezterm.config_builder()

require('platform').apply(config)
require('appearance').apply(config)
require('keys').apply(config)
require('domains').apply(config)

return config
