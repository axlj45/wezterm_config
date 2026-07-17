-- platform.lua
-- OS detection and the handful of settings that genuinely differ per platform:
-- which shell to launch, and the starting directory. Other modules `require`
-- this one to branch on OS, so it must load first.

local wezterm = require('wezterm')

local M = {}

-- wezterm.target_triple looks like:
--   macOS   : aarch64-apple-darwin        (Apple Silicon)
--             x86_64-apple-darwin         (Intel)
--   Linux   : x86_64-unknown-linux-gnu
--   Windows : x86_64-pc-windows-msvc
local triple = wezterm.target_triple
M.is_mac = triple:find('apple') ~= nil
M.is_linux = triple:find('linux') ~= nil
M.is_windows = triple:find('windows') ~= nil

function M.apply(config)
  if M.is_windows then
    -- Prefer PowerShell 7 (pwsh). If you don't have it installed, switch this
    -- to { 'powershell.exe', '-NoLogo' } or { 'cmd.exe' }, or add a WSL entry
    -- in domains.lua and make that your default.
    config.default_prog = { 'pwsh.exe', '-NoLogo' }
    config.default_cwd = wezterm.home_dir
  elseif M.is_mac then
    -- Login shell (-l) so ~/.zprofile and Homebrew's PATH shim get sourced.
    config.default_prog = { '/bin/zsh', '-l' }
  else
    -- Linux: leaving default_prog unset lets wezterm use your $SHELL.
    -- If you want a guaranteed login shell, uncomment one of these:
    -- config.default_prog = { '/usr/bin/zsh', '-l' }
    -- config.default_prog = { '/usr/bin/bash', '-l' }
  end

  return config
end

return M
