-- keys.lua
-- tmux-style leader-key layout. LEADER = CTRL+Space. Press it, release, then
-- the next key. Kept distinct from tmux's CTRL+b prefix so the two don't fight
-- when you're inside a remote tmux. Change the `config.leader` block to taste.

local wezterm = require('wezterm')
local platform = require('platform')
local act = wezterm.action

local M = {}

function M.apply(config)
  -- Leader key (tmux prefix equivalent)
  config.leader = { key = 'Space', mods = 'CTRL', timeout_milliseconds = 1000 }

  config.keys = {
    -- Reload / command palette / fullscreen
    { key = 'R', mods = 'LEADER|SHIFT', action = act.ReloadConfiguration },
    { key = 'P', mods = 'LEADER|SHIFT', action = act.ActivateCommandPalette },
    { key = 'f', mods = 'LEADER', action = act.ToggleFullScreen },

    -- Splits (mirrors tmux: \ side-by-side, - stacked)
    { key = '\\', mods = 'LEADER', action = act.SplitHorizontal({ domain = 'CurrentPaneDomain' }) },
    { key = '-', mods = 'LEADER', action = act.SplitVertical({ domain = 'CurrentPaneDomain' }) },

    -- Pane navigation (vim keys)
    { key = 'h', mods = 'LEADER', action = act.ActivatePaneDirection('Left') },
    { key = 'j', mods = 'LEADER', action = act.ActivatePaneDirection('Down') },
    { key = 'k', mods = 'LEADER', action = act.ActivatePaneDirection('Up') },
    { key = 'l', mods = 'LEADER', action = act.ActivatePaneDirection('Right') },

    -- Pane management
    { key = 'z', mods = 'LEADER', action = act.TogglePaneZoomState },
    { key = 'x', mods = 'LEADER', action = act.CloseCurrentPane({ confirm = true }) },
    { key = 'o', mods = 'LEADER', action = act.RotatePanes('Clockwise') },
    -- Enter a resize sub-mode (hjkl to resize, Esc/Enter to leave)
    { key = 'r', mods = 'LEADER', action = act.ActivateKeyTable({ name = 'resize_pane', one_shot = false }) },

    -- Tabs
    { key = 'c', mods = 'LEADER', action = act.SpawnTab('CurrentPaneDomain') },
    { key = '&', mods = 'LEADER', action = act.CloseCurrentTab({ confirm = true }) },
    { key = 'n', mods = 'LEADER', action = act.ActivateTabRelative(1) },
    { key = 'p', mods = 'LEADER', action = act.ActivateTabRelative(-1) },
    { key = 'Tab', mods = 'CTRL', action = act.ActivateTabRelative(1) },
    { key = 'Tab', mods = 'CTRL|SHIFT', action = act.ActivateTabRelative(-1) },
    -- Rename the active tab
    {
      key = ',',
      mods = 'LEADER',
      action = act.PromptInputLine({
        description = 'Rename tab',
        action = wezterm.action_callback(function(window, pane, line)
          if line then
            window:active_tab():set_title(line)
          end
        end),
      }),
    },

    -- Copy / paste / search / quick-select
    { key = '[', mods = 'LEADER', action = act.ActivateCopyMode },
    { key = ']', mods = 'LEADER', action = act.PasteFrom('Clipboard') },
    { key = '/', mods = 'LEADER', action = act.Search({ CaseInSensitiveString = '' }) },
    { key = ' ', mods = 'LEADER', action = act.QuickSelect },

    -- Workspaces (like tmux sessions)
    { key = 'w', mods = 'LEADER', action = act.ShowLauncherArgs({ flags = 'FUZZY|WORKSPACES' }) },
    {
      key = 'W',
      mods = 'LEADER|SHIFT',
      action = act.PromptInputLine({
        description = 'New workspace name',
        action = wezterm.action_callback(function(window, pane, line)
          if line and line ~= '' then
            window:perform_action(act.SwitchToWorkspace({ name = line }), pane)
          end
        end),
      }),
    },

    -- Domains / launch menu (local shells + your SSH servers)
    { key = 'd', mods = 'LEADER', action = act.ShowLauncherArgs({ flags = 'FUZZY|LAUNCH_MENU_ITEMS|DOMAINS' }) },

    -- Persistence: attach to / detach from the background mux ('main').
    -- Detach leaves everything running; reopen and it's all still there.
    { key = 'A', mods = 'LEADER|SHIFT', action = act.AttachDomain('main') },
    { key = 'D', mods = 'LEADER|SHIFT', action = act.DetachDomain({ DomainName = 'main' }) },

    -- Font size (cross-platform; macOS CMD +/- also work by default)
    { key = '=', mods = 'CTRL', action = act.IncreaseFontSize },
    { key = '-', mods = 'CTRL', action = act.DecreaseFontSize },
    { key = '0', mods = 'CTRL', action = act.ResetFontSize },

    -- Explicit clipboard on Linux/Windows (macOS CMD+C / CMD+V are defaults)
    { key = 'c', mods = 'CTRL|SHIFT', action = act.CopyTo('Clipboard') },
    { key = 'v', mods = 'CTRL|SHIFT', action = act.PasteFrom('Clipboard') },
  }

  -- Jump straight to tab 1..9 with LEADER + number
  for i = 1, 9 do
    table.insert(config.keys, {
      key = tostring(i),
      mods = 'LEADER',
      action = act.ActivateTab(i - 1),
    })
  end

  -- Resize sub-mode entered via LEADER r
  config.key_tables = {
    resize_pane = {
      { key = 'h', action = act.AdjustPaneSize({ 'Left', 2 }) },
      { key = 'j', action = act.AdjustPaneSize({ 'Down', 2 }) },
      { key = 'k', action = act.AdjustPaneSize({ 'Up', 2 }) },
      { key = 'l', action = act.AdjustPaneSize({ 'Right', 2 }) },
      { key = 'Escape', action = 'PopKeyTable' },
      { key = 'Enter', action = 'PopKeyTable' },
    },
  }

  -- Mouse: CTRL+click opens the link under the cursor
  config.mouse_bindings = {
    {
      event = { Up = { streak = 1, button = 'Left' } },
      mods = 'CTRL',
      action = act.OpenLinkAtMouseCursor,
    },
  }

  return config
end

return M