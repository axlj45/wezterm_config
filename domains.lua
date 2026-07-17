-- domains.lua
-- Multiplexing domains + the launch menu (LEADER + d opens the launcher).
-- Handles both LOCAL persistence (a background unix mux) and the REMOTE
-- "server" half of your workflow (SSH domains).
--
-- SSH domains with multiplexing = 'WezTerm' behave like tmux, but native:
-- panes/tabs live on the remote host and survive disconnects. You reattach
-- with `LEADER d` -> pick the domain, or from the CLI: `wezterm connect NAME`.
-- multiplexing = 'None' is just a convenience wrapper over plain ssh.

local wezterm = require('wezterm')
local platform = require('platform')

local M = {}

function M.apply(config)
  -- -------------------------------------------------------------------------
  -- Local persistence (native, no tmux)
  -- -------------------------------------------------------------------------
  -- A unix domain runs a headless mux server in the background. Your panes,
  -- tabs, and workspaces live in it, so you can quit/reopen WezTerm (or close
  -- the window) and everything is still running when you come back.
  --
  -- Persists across: quitting the GUI, closing a window, GUI crashes/updates.
  -- Does NOT persist across: a full reboot (the processes die, like tmux
  --   without resurrect). See the README for the session-manager option.
  config.unix_domains = {
    { name = 'main' },
  }

  -- "Always live in the mux": every new WezTerm window auto-connects to it, so
  -- persistence is the default with zero thought. Comment this line out if you
  -- prefer tmux-style manual sessions (start local, attach with LEADER+A).
  config.default_gui_startup_args = { 'connect', 'main' }

  -- NOTE: Hosts already in ~/.ssh/config appear automatically in the LEADER+d
  -- launcher as "SSHMUX:hostname" (persistent) and "SSH:hostname" (plain). You
  -- may not need to define anything here. Use explicit domains below only when
  -- you want extra control (pin the binary path, auto-connect, etc.).


  -- Launch menu entries, per OS.
  local menu = {}
  if platform.is_windows then
    table.insert(menu, { label = 'PowerShell', args = { 'pwsh.exe', '-NoLogo' } })
    table.insert(menu, { label = 'Command Prompt', args = { 'cmd.exe' } })
    -- WSL (uncomment if installed):
    -- table.insert(menu, { label = 'WSL: Ubuntu', args = { 'wsl.exe', '-d', 'Ubuntu' } })
  else
    table.insert(menu, { label = 'zsh (login)', args = { 'zsh', '-l' } })
    table.insert(menu, { label = 'bash (login)', args = { 'bash', '-l' } })
  end
  config.launch_menu = menu

  return config
end

return M