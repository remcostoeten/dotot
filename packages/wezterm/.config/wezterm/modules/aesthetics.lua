local module = {}

-- Get aesthetic configuration
function module.getConfig()
  return {
    -- Font and spacing settings
    line_height = 1.25,
    cell_width = 1.0,
    
    -- Window padding - generous padding for aesthetic look
    window_padding = {
      left = 24,
      right = 24,
      top = 12,
      bottom = 12,
    },
    
    -- UI element visibility - clean, minimal look
    hide_tab_bar_if_only_one_tab = true,
    show_tab_index_in_tab_bar = false,
    show_tabs_in_tab_bar = false,
    use_fancy_tab_bar = false,
    enable_tab_bar = false,
    
    -- Window decorations - minimal
    window_decorations = 'NONE',
    
    -- Scrollbar
    enable_scroll_bar = false,
    
    -- Window behavior
    window_background_opacity = 0.95,
    text_background_opacity = 1.0,
    
    -- Cursor
    cursor_blink_rate = 700,
    cursor_blink_ease_in = 'Ease',
    cursor_blink_ease_out = 'Ease',
    
    -- Visual bell
    visual_bell = {
      fade_in_function = 'EaseIn',
      fade_in_duration_ms = 150,
      fade_out_function = 'EaseOut',
      fade_out_duration_ms = 150,
    },
    
    -- Performance
    max_fps = 144,
    enable_kitty_graphics = true,
    
    -- Window startup
    initial_cols = 120,
    initial_rows = 30,
    
    -- Animation
    animation_fps = 60,
    
    -- Allow for better font rendering
    freetype_load_target = 'HorizontalLcd',
    freetype_render_target = 'HorizontalLcd',
  }
end

return module