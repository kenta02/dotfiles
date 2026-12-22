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

-- ペイン(画面分割)操作のショートカット
local act = wezterm.action
-- Windows では SUPER(Winキー) が OS のショートカットと重なるため ALT を使う
local is_windows = wezterm.target_triple:find("windows") ~= nil
local mod = is_windows and "ALT" or "SUPER"
local move_mod = is_windows and "CTRL|ALT" or move_mod
if is_windows then
  config.default_prog = { "pwsh.exe", "-NoLogo" }
end
config.keys = {
  -- Cmd + D: 左右に分割
  { key = "d", mods = mod, action = act.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
  -- Cmd + Shift + D: 上下に分割
  { key = "D", mods = mod .. "|SHIFT", action = act.SplitVertical({ domain = "CurrentPaneDomain" }) },
  -- Cmd + Option + 矢印: ペイン移動
  { key = "LeftArrow", mods = move_mod, action = act.ActivatePaneDirection("Left") },
  { key = "RightArrow", mods = move_mod, action = act.ActivatePaneDirection("Right") },
  { key = "UpArrow", mods = move_mod, action = act.ActivatePaneDirection("Up") },
  { key = "DownArrow", mods = move_mod, action = act.ActivatePaneDirection("Down") },
  -- Cmd + W: 今のペインを閉じる(最後の1つならタブが閉じる)
  { key = "w", mods = mod, action = act.CloseCurrentPane({ confirm = true }) },
  -- Cmd + Shift + Enter: ペインの最大化/解除
  { key = "Enter", mods = mod .. "|SHIFT", action = act.TogglePaneZoomState },
}

return config