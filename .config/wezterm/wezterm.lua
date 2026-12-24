local wezterm = require 'wezterm'
local config = wezterm.config_builder()

config.automatically_reload_config = true
config.font_size = 12.0
config.use_ime = true
config.window_background_opacity = 0.85
config.macos_window_background_blur = 20
config.window_decorations = "RESIZE"
config.hide_tab_bar_if_only_one_tab = true

 config.window_frame = {
   inactive_titlebar_bg = "none",
   active_titlebar_bg = "none",
 }
 config.window_background_gradient = {
   colors = { "#000000" },
 }
config.show_new_tab_button_in_tab_bar = false
config.show_close_tab_button_in_tabs = false
config.colors = {
  tab_bar = {
    inactive_tab_edge = "none",
  },
}
local SOLID_LEFT_ARROW = wezterm.nerdfonts.ple_lower_right_triangle
local SOLID_RIGHT_ARROW = wezterm.nerdfonts.ple_upper_left_triangle

wezterm.on("format-tab-title", function(tab, tabs, panes, config, hover, max_width)
  local background = "#5c6d74"
  local foreground = "#FFFFFF"
  local edge_background = "none"
  if tab.is_active then
    background = "#ae8b2d"
    foreground = "#FFFFFF"
  end
  local edge_foreground = background
  local title = "   " .. wezterm.truncate_right(tab.active_pane.title, max_width - 1) .. "   "
  return {
    { Background = { Color = edge_background } },
    { Foreground = { Color = edge_foreground } },
    { Text = SOLID_LEFT_ARROW },
     { Background = { Color = background } },
     { Foreground = { Color = foreground } },
    { Text = title },
    { Background = { Color = edge_background } },
    { Foreground = { Color = edge_foreground } },
    { Text = SOLID_RIGHT_ARROW },
  }
end)

local act = wezterm.action
local is_windows = wezterm.target_triple:find("windows") ~= nil

if is_windows then
  -- Mac の背景ぼかしに相当する効果 (Windows 11)
  config.win32_system_backdrop = "Acrylic"

  -- フォント: Nerd Font (Powerline記号・アイコン) + 日本語は等幅のBIZ UDゴシック
  config.font = wezterm.font_with_fallback {
    "JetBrainsMono Nerd Font",
    "BIZ UDGothic",
  }

  -- 既定シェル: Git Bash (ログインシェル)
  local git_bash = { "C:\\Program Files\\Git\\bin\\bash.exe", "-i", "-l" }
  config.default_prog = git_bash

  -- ランチャーメニュー (Ctrl+Shift+L)
  config.launch_menu = {
    { label = "Git Bash", args = git_bash },
    { label = "PowerShell 7", args = { "pwsh.exe", "-NoLogo" } },
    { label = "Windows PowerShell 5.1", args = { "powershell.exe", "-NoLogo" } },
  }
end

-- ペイン(画面分割)操作のショートカット
if is_windows then
  config.keys = {
    { key = 'L', mods = 'CTRL|SHIFT', action = act.ShowLauncherArgs { flags = 'FUZZY|LAUNCH_MENU_ITEMS' } },

    -- 分割 (Ctrl+Alt)
    { key = 'v', mods = 'CTRL|ALT', action = act.SplitHorizontal { domain = 'CurrentPaneDomain' } }, -- 左右に分割
    { key = '+', mods = 'CTRL|ALT', action = act.SplitHorizontal { domain = 'CurrentPaneDomain' } },
    { key = '+', mods = 'CTRL|ALT|SHIFT', action = act.SplitHorizontal { domain = 'CurrentPaneDomain' } },
    { key = '*', mods = 'CTRL|ALT', action = act.SplitVertical { domain = 'CurrentPaneDomain' } },
    { key = '*', mods = 'CTRL|ALT|SHIFT', action = act.SplitVertical { domain = 'CurrentPaneDomain' } },
    { key = 's', mods = 'CTRL|ALT', action = act.SplitVertical { domain = 'CurrentPaneDomain' } }, -- 上下に分割

    -- ペイン移動 (Ctrl+Alt + h/j/k/l)
    { key = 'h', mods = 'CTRL|ALT', action = act.ActivatePaneDirection 'Left' },
    { key = 'j', mods = 'CTRL|ALT', action = act.ActivatePaneDirection 'Down' },
    { key = 'k', mods = 'CTRL|ALT', action = act.ActivatePaneDirection 'Up' },
    { key = 'l', mods = 'CTRL|ALT', action = act.ActivatePaneDirection 'Right' },

    -- ペインを閉じる / ズーム切替
    { key = 'w', mods = 'CTRL|ALT', action = act.CloseCurrentPane { confirm = true } },
    { key = 'z', mods = 'CTRL|ALT', action = act.TogglePaneZoomState },

    -- サイズ調整 (Ctrl+Alt+Shift + h/j/k/l)
    { key = 'H', mods = 'CTRL|ALT|SHIFT', action = act.AdjustPaneSize { 'Left', 5 } },
    { key = 'J', mods = 'CTRL|ALT|SHIFT', action = act.AdjustPaneSize { 'Down', 5 } },
    { key = 'K', mods = 'CTRL|ALT|SHIFT', action = act.AdjustPaneSize { 'Up', 5 } },
    { key = 'L', mods = 'CTRL|ALT|SHIFT', action = act.AdjustPaneSize { 'Right', 5 } },

    -- Mac と同じ操作 (Cmd を Alt に置き換え)
    { key = 'd', mods = 'ALT', action = act.SplitHorizontal { domain = 'CurrentPaneDomain' } },
    { key = 'D', mods = 'ALT|SHIFT', action = act.SplitVertical { domain = 'CurrentPaneDomain' } },
    { key = 'LeftArrow', mods = 'CTRL|ALT', action = act.ActivatePaneDirection 'Left' },
    { key = 'RightArrow', mods = 'CTRL|ALT', action = act.ActivatePaneDirection 'Right' },
    { key = 'UpArrow', mods = 'CTRL|ALT', action = act.ActivatePaneDirection 'Up' },
    { key = 'DownArrow', mods = 'CTRL|ALT', action = act.ActivatePaneDirection 'Down' },
    { key = 'w', mods = 'ALT', action = act.CloseCurrentPane { confirm = true } },
    { key = 'Enter', mods = 'ALT|SHIFT', action = act.TogglePaneZoomState },
  }
else
  config.keys = {
    -- Cmd + D: 左右に分割
    { key = "d", mods = "SUPER", action = act.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
    -- Cmd + Shift + D: 上下に分割
    { key = "D", mods = "SUPER|SHIFT", action = act.SplitVertical({ domain = "CurrentPaneDomain" }) },
    -- Cmd + Option + 矢印: ペイン移動
    { key = "LeftArrow", mods = "SUPER|ALT", action = act.ActivatePaneDirection("Left") },
    { key = "RightArrow", mods = "SUPER|ALT", action = act.ActivatePaneDirection("Right") },
    { key = "UpArrow", mods = "SUPER|ALT", action = act.ActivatePaneDirection("Up") },
    { key = "DownArrow", mods = "SUPER|ALT", action = act.ActivatePaneDirection("Down") },
    -- Cmd + W: 今のペインを閉じる(最後の1つならタブが閉じる)
    { key = "w", mods = "SUPER", action = act.CloseCurrentPane({ confirm = true }) },
    -- Cmd + Shift + Enter: ペインの最大化/解除
    { key = "Enter", mods = "SUPER|SHIFT", action = act.TogglePaneZoomState },
  }
end

return config
