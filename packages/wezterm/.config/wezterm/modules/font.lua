local wezterm = require 'wezterm'

return {
  -- Primary font configuration
  font = wezterm.font_with_fallback {
    {
      family = 'JetBrains Mono',
      harfbuzz_features = {
        'calt', -- Contextual alternates
        'liga', -- Standard ligatures
      },
    },
    { family = 'Symbols Nerd Font Mono' }, -- Fallback for icons
  },
  
  -- Font size and spacing
  font_size = 16,
  line_height = 1.1,
  cell_width = 1.05, -- 5% extra letter spacing
  
  -- Font rules for bold and italic
  font_rules = {
    {
      intensity = 'Bold',
      font = wezterm.font('JetBrains Mono', {
        weight = 'Bold',
      }),
    },
    {
      italic = true,
      font = wezterm.font('JetBrains Mono', {
        style = 'Italic',
      }),
    },
    {
      intensity = 'Bold',
      italic = true,
      font = wezterm.font('JetBrains Mono', {
        weight = 'Bold',
        style = 'Italic',
      }),
    },
  },
}