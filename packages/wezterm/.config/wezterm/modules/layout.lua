return {
  -- Window appearance
  window_decorations = 'NONE', -- Remove title bar
  window_background_opacity = 0.95, -- 95% opacity (subtle transparency)
  
  -- Window padding
  window_padding = {
    left = 0,
    right = 0,
    top = 0,
    bottom = 0,
  },
  
  -- Tab bar
  hide_tab_bar_if_only_one_tab = true,
  tab_bar_at_bottom = false,
  use_fancy_tab_bar = true,
  
  -- Cursor
  cursor_blink_rate = 0, -- Disable cursor blinking
  default_cursor_style = 'Block',
  
  -- Performance and rendering
  max_fps = 120,
  prefer_egl = true,
  
  -- Scrollback
  scrollback_lines = 10000,
  
  -- macOS specific (ignored on Linux but harmless)
  macos_window_background_blur = 40,
}