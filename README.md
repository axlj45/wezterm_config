# WezTerm Configuration

A modular, cross-platform [WezTerm](https://wezterm.org) config shared across
macOS, Linux, and Windows. One checkout, one set of keybindings, everywhere —
work laptop, home machine, and remote servers.

The layout is deliberately split into small files so each concern is easy to
find and edit. `wezterm.lua` is a thin entry point; everything else lives in a
focused module.

---

## Layout

| File | Responsibility |
|------|----------------|
| `wezterm.lua` | Entry point. Builds the config object and applies each module in order. |
| `platform.lua` | OS detection (`is_mac` / `is_linux` / `is_windows`) plus the per-OS default shell and starting directory. Loaded first; other modules branch on it. |
| `appearance.lua` | Fonts, color scheme, window chrome, tab bar, cursor, and the live status line / tab titles. |
| `keys.lua` | Leader key, all keybindings, the resize sub-mode, and mouse bindings. |
| `domains.lua` | SSH/multiplexing domains for remote servers, plus the per-OS launch menu. |

Each module exposes an `apply(config)` function that mutates and returns the
shared config table.

---

## Prerequisites: a Nerd Font

The status bar and tab icons rely on a [Nerd Font](https://www.nerdfonts.com/).
Without one, glyphs render as tofu boxes. The config asks for **JetBrainsMono
Nerd Font** (with plain JetBrains Mono and Symbols Nerd Font as fallbacks).

- **macOS:** `brew install --cask font-jetbrains-mono-nerd-font`
- **Linux (Debian/Ubuntu):** `sudo apt install fonts-jetbrains-mono` — or download
  the JetBrainsMono zip from the Nerd Fonts releases into `~/.local/share/fonts`,
  then `fc-cache -f`.
- **Windows:** download the JetBrainsMono zip from Nerd Fonts, select all `.ttf`
  files, right-click → **Install**.

To use a different font, change `config.font` in `appearance.lua`.

---

## Installation

Drop all five `.lua` files into your WezTerm config directory. The same path
works on every OS, so you can symlink or `git clone` this repo there and stay in
sync:

- **macOS / Linux:** `~/.config/wezterm/`
- **Windows:** `~/.config/wezterm/` (also works; `~/.wezterm.lua` is the legacy path)

WezTerm automatically adds the config directory to the Lua module path, so the
`require('platform')` style imports resolve with no extra setup.

Reload after any change with **`LEADER` then `Shift+R`** — no restart needed.

---

## The leader key

This config uses a **leader key** (a prefix, borrowed from tmux/Vim). You press
it, release, then press the next key — that second key triggers the command.

The leader is **`CTRL+Space`**. When you press it, a `LEADER` indicator lights up
in the status bar and WezTerm waits ~1 second for the follow-up key.

Throughout this document, **`LEADER x`** means: press `CTRL+Space`, release, then
press `x`. It is *not* held down.

`CTRL+Space` was chosen so it doesn't collide with shell line-editing keys and
stays distinct from tmux's default `CTRL+b` prefix — important because whatever
WezTerm claims as its leader is consumed before it reaches a remote tmux.

To change it, edit one line in `keys.lua`:

```lua
config.leader = { key = 'Space', mods = 'CTRL', timeout_milliseconds = 1000 }
```

> **Shifted symbols:** for a binding like `LEADER &`, the `&` already implies
> Shift (it's `Shift+7` on a US layout), so you press `CTRL+Space`, release, then
> `Shift+7`. Letters are the exception — those spell Shift out explicitly, e.g.
> `LEADER W` is `CTRL+Space` then `Shift+W`.

---

## Keybindings

### Panes

| Action | Keys |
|--------|------|
| Split side-by-side | `LEADER \` |
| Split stacked | `LEADER -` |
| Move between panes | `LEADER h` / `j` / `k` / `l` |
| Zoom pane (toggle fullscreen within tab) | `LEADER z` |
| Rotate panes | `LEADER o` |
| Close pane (confirms) | `LEADER x` |
| Enter resize mode | `LEADER r` |

**Resize mode:** after `LEADER r`, use `h` / `j` / `k` / `l` to resize the active
pane (2 cells per press). It stays active so you can repeat. Press `Esc` or
`Enter` to exit. The status bar shows `RESIZE_PANE` while it's active.

### Tabs

| Action | Keys |
|--------|------|
| New tab | `LEADER c` |
| Close tab (confirms) | `LEADER &` |
| Next / previous tab | `LEADER n` / `LEADER p` |
| Next / previous tab (alt) | `CTRL+Tab` / `CTRL+Shift+Tab` |
| Jump to tab 1–9 | `LEADER 1` … `LEADER 9` |
| Rename tab | `LEADER ,` |

### Workspaces (like tmux sessions)

| Action | Keys |
|--------|------|
| Switch workspace (fuzzy list) | `LEADER w` |
| Create new named workspace | `LEADER W` |

### Copy, paste & search

| Action | Keys |
|--------|------|
| Enter copy mode | `LEADER [` |
| Paste from clipboard | `LEADER ]` |
| Search scrollback | `LEADER /` |
| Quick-select (grab URLs, hashes, paths) | `LEADER Space` |
| Copy (Linux/Windows) | `CTRL+Shift+C` |
| Paste (Linux/Windows) | `CTRL+Shift+V` |

> On macOS, the default `CMD+C` / `CMD+V` also work.

### Domains & remote servers

| Action | Keys |
|--------|------|
| Open launcher (local shells + SSH domains) | `LEADER d` |

### Window & session

| Action | Keys |
|--------|------|
| Reload config | `LEADER R` |
| Command palette | `LEADER P` |
| Toggle fullscreen | `LEADER f` |
| Attach to persistence mux | `LEADER A` |
| Detach from persistence mux | `LEADER D` |
| Increase / decrease / reset font size | `CTRL+=` / `CTRL+-` / `CTRL+0` |

### Mouse

| Action | Keys |
|--------|------|
| Open link under cursor | `CTRL+Click` |

---

## Appearance

Set in `appearance.lua`. The values most people tweak first:

- **Color scheme:** `config.color_scheme = 'Catppuccin Mocha'`. Swap for any
  built-in — e.g. `'Tokyo Night'`, `'Gruvbox dark, hard (base16)'`,
  `'Kanagawa (Gogh)'`, `'Nord (base16)'`.
- **Font size:** `14.0` on macOS, `11.0` elsewhere (DPI conventions differ).
- **Window opacity:** `0.96`, with a `20`-radius background blur on macOS.
- **Tab bar:** retro (non-fancy) style, pinned to the bottom, with custom tab
  titles (`index: process`).
- **Status line:** shows a `LEADER` indicator, the active key-table (e.g.
  `RESIZE_PANE`), the current workspace, and a clock.
- **Cursor:** blinking bar. **Scrollback:** 10,000 lines.

---

## Platform defaults

Set in `platform.lua`:

- **macOS:** launches `/bin/zsh -l` (login shell, so `~/.zprofile` and Homebrew's
  PATH are sourced).
- **Windows:** launches `pwsh.exe -NoLogo` (PowerShell 7). Change to
  `powershell.exe` or `cmd.exe` if you don't have pwsh, or add a WSL entry in
  `domains.lua`.
- **Linux:** leaves `default_prog` unset so your `$SHELL` is used. Uncomment a
  line in `platform.lua` to force a specific login shell.

---

## Local persistence

Configured in `domains.lua`. A background **unix mux server** holds your panes,
tabs, and workspaces, so you can quit and reopen WezTerm (or close a window) and
find everything still running.

By default the config **auto-connects** every new window to the mux (`main`), so
persistence "just happens" — no thought required. Quit with `CMD+Q`, reopen, and
your layout and running processes are back.

- **Detach** (leave it all running, drop back out): `LEADER D`
- **Attach / reattach** to the mux: `LEADER A`

Prefer explicit, tmux-style sessions instead of always-on? Comment out the
`config.default_gui_startup_args` line in `domains.lua`; new windows then start
local, and you enter the persistent mux only when you press `LEADER A`.

**What it survives:** quitting the GUI, closing windows, GUI crashes and updates.
**What it doesn't:** a full reboot — the processes die, exactly as tmux does
without a resurrect plugin. For layout save/restore across reboots, see the
[wezterm-session-manager](https://github.com/danielcopper/wezterm-session-manager)
project.

> **Linux note:** `default_gui_startup_args` is ignored when WezTerm is launched
> from its `.desktop` application-menu entry (a known quirk). Launch from a
> keybinding/command, or edit the `.desktop` `Exec` line, if you want auto-connect
> from the app menu.

---

## Remote servers & multiplexing

WezTerm can multiplex to remote hosts natively — panes and tabs live on the
server and survive disconnects, like tmux but rendered by your local GUI. The
**server needs no GUI**, only the headless `wezterm` binary.

**On each server (Debian/Ubuntu):**

```bash
curl -fsSL https://apt.fury.io/wez/gpg.key | sudo gpg --yes --dearmor -o /usr/share/keyrings/wezterm-fury.gpg
echo 'deb [signed-by=/usr/share/keyrings/wezterm-fury.gpg] https://apt.fury.io/wez/ * *' | sudo tee /etc/apt/sources.list.d/wezterm.list
sudo apt update && sudo apt install wezterm
```

**Connecting:** hosts already in your `~/.ssh/config` appear automatically in the
`LEADER d` launcher as:

- `SSHMUX:hostname` — persistent multiplexed session (requires wezterm on the
  remote)
- `SSH:hostname` — plain SSH (no persistence, nothing needed on the remote)

For extra control (pin the binary path, auto-connect), define explicit
`ssh_domains` in `domains.lua`.

**Persistence workflow:**

1. `LEADER d` → pick `SSHMUX:yourhost`.
2. Work as normal — all the same keybindings apply.
3. To leave, open the command palette (`LEADER P`) and run **DETACH**, or just
   close the window. The remote session keeps running.
4. Reconnect to the same `SSHMUX:` domain to reattach — panes, processes, and
   scrollback are all still there.

> **Prefer to keep servers minimal?** Use the plain `SSH:` domain and run tmux on
> the server for persistence — no large binary to install or maintain remotely.
> A reasonable split is: native mux on the one or two dev boxes you live in,
> tmux everywhere else.

> The remote mux server reads its **own** config from `~/.config/wezterm/` on the
> server (appearance/keys are client-side and ignored there). A minimal or empty
> `wezterm.lua` on the server is fine.

---

## Customization quick reference

| Want to change… | Edit |
|-----------------|------|
| Leader key | `keys.lua` → `config.leader` |
| A keybinding | `keys.lua` → `config.keys` |
| Theme / font / opacity / tab bar | `appearance.lua` |
| Default shell per OS | `platform.lua` |
| Remote servers / launch menu | `domains.lua` |

---

## Troubleshooting

- **Icons show as boxes** → install a Nerd Font (see Prerequisites).
- **`CTRL+Space` does nothing** → an OS-level input-method shortcut may be
  claiming it. On macOS check System Settings → Keyboard → Shortcuts / Input
  Sources.
- **A binding errors on reload** → check the exact action/flag names against the
  [WezTerm docs](https://wezterm.org/config/lua/keyassignment/index.html); flag
  and action names are case-sensitive.
- **Remote colors look off** → the remote mux reads its own config; ensure a
  `wezterm.lua` exists (even an empty one) in `~/.config/wezterm/` on the server.
- **A shell/domain config change doesn't take effect** → the background mux
  server is still running with the old config. Quit WezTerm and run
  `pkill wezterm-mux-server` (or reboot) to reset it, then relaunch.