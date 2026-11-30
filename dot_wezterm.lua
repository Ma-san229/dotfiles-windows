-- 元の Ghostty config を WezTerm へ移植したもの
local wezterm = require("wezterm")
local act = wezterm.action
local config = wezterm.config_builder()

-- theme = catppuccin-mocha
config.color_scheme = "Catppuccin Mocha"

-- font-family = "JetBrains Mono" / font-size = 13
config.font = wezterm.font_with_fallback({
  "JetBrains Mono",          -- WezTerm 内蔵。追加インストール不要
  "JetBrainsMono Nerd Font",
  "Consolas",
})
config.font_size = 13.0

-- cursor-style = bar
config.default_cursor_style = "SteadyBar"

-- window-decoration = true
config.window_decorations = "TITLE | RESIZE"

-- window-padding-x = 12 / window-padding-y = 8
config.window_padding = { left = 12, right = 12, top = 8, bottom = 8 }

-- background-opacity = 0.95
config.window_background_opacity = 0.95

-- mouse-hide-while-typing = true
config.hide_mouse_cursor_when_typing = true

-- confirm-close-surface = false
config.window_close_confirmation = "NeverPrompt"

-- copy-on-select = clipboard （選択したその場でクリップボードへ）
config.mouse_bindings = {
  {
    event = { Up = { streak = 1, button = "Left" } },
    mods = "NONE",
    action = act.CompleteSelection("Clipboard"),
  },
}

config.default_prog = { "pwsh.exe", "-NoLogo" }
config.scrollback_lines = 10000
config.use_fancy_tab_bar = false
config.hide_tab_bar_if_only_one_tab = true

-- keybind: 分割とペイン移動（Ghostty 版と同じ割り当て）
config.keys = {
  { key = "e", mods = "CTRL|SHIFT", action = act.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
  { key = "o", mods = "CTRL|SHIFT", action = act.SplitVertical({ domain = "CurrentPaneDomain" }) },
  { key = "h", mods = "CTRL|SHIFT", action = act.ActivatePaneDirection("Left") },
  { key = "l", mods = "CTRL|SHIFT", action = act.ActivatePaneDirection("Right") },
  { key = "k", mods = "CTRL|SHIFT", action = act.ActivatePaneDirection("Up") },
  { key = "j", mods = "CTRL|SHIFT", action = act.ActivatePaneDirection("Down") },
  { key = "w", mods = "CTRL|SHIFT", action = act.CloseCurrentPane({ confirm = false }) },
  { key = "z", mods = "CTRL|SHIFT", action = act.TogglePaneZoomState },
}

return config
