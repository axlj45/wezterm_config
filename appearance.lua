-- appearance.lua
-- Fonts, colors, window chrome, tab bar, cursor, and the two live-updating
-- event handlers (tab titles + right-hand status line).

local wezterm = require('wezterm')
local platform = require('platform')

local M = {}

-- ---------------------------------------------------------------------------
-- Custom tab titles: "  1: nvim  " style, truncated to fit.
-- ---------------------------------------------------------------------------
wezterm.on('format-tab-title', function(tab, tabs, panes, cfg, hover, max_width)
  local title = tab.tab_title
  if not title or #title == 0 then
    title = tab.active_pane.title
  end
  title = title:gsub('%.exe$', '') -- trim the .exe noise on Windows

  local index = tab.tab_index + 1
  local text = string.format(' %d: %s ', index, title)

  if #text > max_width then
    text = wezterm.truncate_right(text, max_width - 1) .. '…'
  end
  return text
end)

-- ---------------------------------------------------------------------------
-- Right status line: LEADER indicator, active key-table (e.g. RESIZE),
-- workspace name, and a clock.
-- ---------------------------------------------------------------------------
wezterm.on('update-status', function(window, pane)
  local cells = {}

  if window:leader_is_active() then
    table.insert(cells, { Foreground = { AnsiColor = 'Fuchsia' } })
    table.insert(cells, { Text = ' LEADER ' })
  end

  local kt = window:active_key_table()
  if kt then
    table.insert(cells, { Foreground = { AnsiColor = 'Olive' } })
    table.insert(cells, { Text = ' ' .. kt:upper() .. ' ' })
  end

  table.insert(cells, { Foreground = { AnsiColor = 'Teal' } })
  table.insert(cells, { Text = ' ' .. window:active_workspace() .. ' ' })

  table.insert(cells, { Foreground = { AnsiColor = 'Silver' } })
  table.insert(cells, { Text = wezterm.strftime(' %a %d %b  %H:%M ') })

  window:set_right_status(wezterm.format(cells))
end)

function M.apply(config)
  config.font = wezterm.font_with_fallback({
    { family = 'JetBrainsMono Nerd Font', weight = 'Medium' },
    'JetBrains Mono',
    'Symbols Nerd Font Mono', -- glyph fallback if the main font lacks icons
  })
  -- macOS points are physically smaller; bump size there.
  config.font_size = platform.is_mac and 14.0 or 11.0
  config.line_height = 1.05
  config.warn_about_missing_glyphs = false

  -- Color scheme. This is a built-in; browse the gallery in the docs and just
  -- change the string. Try: 'Tokyo Night', 'Gruvbox dark, hard (base16)',
  -- 'Kanagawa (Gogh)', 'Nord (base16)'.
  config.color_scheme = 'Catppuccin Mocha'

  -- Window chrome
  config.window_decorations = platform.is_mac and 'RESIZE' or 'TITLE | RESIZE'
  config.window_background_opacity = 0.96
  config.macos_window_background_blur = 20 -- ignored off macOS
  config.window_padding = { left = 8, right = 8, top = 6, bottom = 4 }
  config.adjust_window_size_when_changing_font_size = false
  config.window_close_confirmation = 'NeverPrompt'

  -- Tab bar (retro/compact style; pairs with the format-tab-title above)
  config.use_fancy_tab_bar = false
  config.tab_bar_at_bottom = true
  config.hide_tab_bar_if_only_one_tab = false
  config.tab_max_width = 32
  config.show_new_tab_button_in_tab_bar = false

  -- Cursor + scrollback
  config.default_cursor_style = 'BlinkingBar'
  config.cursor_blink_rate = 500
  config.scrollback_lines = 10000
  config.enable_scroll_bar = false

  -- Misc quality-of-life
  config.audible_bell = 'Disabled'
  config.max_fps = 120

  return config
end

return M
