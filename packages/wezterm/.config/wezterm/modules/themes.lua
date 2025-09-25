local wezterm = require 'wezterm'

-- Current theme state
local current_theme = 'Catppuccin Mocha'

-- Define custom Pumpkin Spice theme
local pumpkin_spice = {
  -- Terminal colors
  foreground = '#E8D5B7',
  background = '#2D1B0E',
  cursor_bg = '#FF8C42',
  cursor_fg = '#2D1B0E',
  cursor_border = '#FF8C42',
  selection_fg = '#2D1B0E',
  selection_bg = '#D2691E',
  scrollbar_thumb = '#A0522D',
  split = '#8B4513',

  -- ANSI colors
  ansi = {
    '#3C2415',  -- black
    '#D2691E',  -- red (burnt orange)
    '#228B22',  -- green (forest green)
    '#FF8C42',  -- yellow (pumpkin)
    '#CD853F',  -- blue (peru)
    '#A0522D',  -- magenta (sienna)
    '#8FBC8F',  -- cyan (dark sea green)
    '#F5DEB3',  -- white (wheat)
  },

  -- Bright ANSI colors
  brights = {
    '#5D4037',  -- bright black (brown)
    '#FF6347',  -- bright red (tomato)
    '#32CD32',  -- bright green (lime green)
    '#FFA500',  -- bright yellow (orange)
    '#DEB887',  -- bright blue (burlywood)
    '#D2691E',  -- bright magenta (chocolate)
    '#98FB98',  -- bright cyan (pale green)
    '#FFFAF0',  -- bright white (floral white)
  },

  -- Indexed colors for 256-color support
  indexed = {
    [16] = '#8B4513',  -- saddle brown
    [17] = '#A0522D',  -- sienna
  },

  -- Tab bar colors
  tab_bar = {
    background = '#1A0F08',
    active_tab = {
      bg_color = '#FF8C42',
      fg_color = '#2D1B0E',
      intensity = 'Bold',
    },
    inactive_tab = {
      bg_color = '#3C2415',
      fg_color = '#D2691E',
    },
    inactive_tab_hover = {
      bg_color = '#5D4037',
      fg_color = '#FF8C42',
    },
    new_tab = {
      bg_color = '#2D1B0E',
      fg_color = '#D2691E',
    },
    new_tab_hover = {
      bg_color = '#3C2415',
      fg_color = '#FF8C42',
    },
  },
}

-- Theme toggle function
local function toggle_theme(window, pane)
  local overrides = window:get_config_overrides() or {}
  
  if current_theme == 'Catppuccin Mocha' then
    current_theme = 'Pumpkin Spice'
    overrides.color_scheme = 'Pumpkin Spice'
    overrides.colors = pumpkin_spice
    window:toast_notification('WezTerm', 'Switched to Pumpkin Spice theme 🎃', nil, 2000)
  else
    current_theme = 'Catppuccin Mocha'
    overrides.color_scheme = 'Catppuccin Mocha'
    overrides.colors = nil  -- Remove custom colors to use built-in scheme
    window:toast_notification('WezTerm', 'Switched to Catppuccin Mocha theme 🌙', nil, 2000)
  end
  
  window:set_config_overrides(overrides)
end

-- Register the theme toggle event
wezterm.on('toggle-theme', toggle_theme)

-- Export theme configuration
return {
  -- Default theme
  color_scheme = 'Catppuccin Mocha',
  
  -- Register custom color schemes
  color_schemes = {
    ['Pumpkin Spice'] = pumpkin_spice,
  },
  
  -- Theme utilities (not directly used by WezTerm config but available for reference)
  _theme_utils = {
    current_theme = function() return current_theme end,
    toggle_theme = toggle_theme,
    themes = {
      catppuccin = 'Catppuccin Mocha',
      pumpkin_spice = 'Pumpkin Spice',
    }
  }
}