local wezterm = require 'wezterm'
local act = wezterm.action

return {
  keys = {
    -- Theme toggling (F12)
    {
      key = 'F12',
      action = wezterm.action.EmitEvent 'toggle-theme',
    },
    
    -- Reload configuration (Ctrl+Shift+R)
    {
      key = 'R',
      mods = 'CTRL|SHIFT',
      action = act.ReloadConfiguration,
    },
    
    -- Copy/Paste
    {
      key = 'C',
      mods = 'CTRL|SHIFT',
      action = act.CopyTo 'Clipboard',
    },
    {
      key = 'V',
      mods = 'CTRL|SHIFT',
      action = act.PasteFrom 'Clipboard',
    },
    
    -- Tab management
    {
      key = 'T',
      mods = 'CTRL|SHIFT',
      action = act.SpawnTab 'CurrentPaneDomain', -- New tab
    },
    {
      key = 'W',
      mods = 'CTRL|SHIFT',
      action = act.CloseCurrentTab { confirm = true }, -- Close tab
    },
    
    -- Tab navigation
    {
      key = 'Tab',
      mods = 'CTRL',
      action = act.ActivateTabRelative(1), -- Next tab
    },
    {
      key = 'Tab',
      mods = 'CTRL|SHIFT',
      action = act.ActivateTabRelative(-1), -- Previous tab
    },
    
    -- Pane splitting
    {
      key = 'D',
      mods = 'CTRL|SHIFT',
      action = act.SplitHorizontal { domain = 'CurrentPaneDomain' }, -- Split right
    },
    {
      key = 'D',
      mods = 'CTRL|ALT',
      action = act.SplitVertical { domain = 'CurrentPaneDomain' }, -- Split down
    },
    
    -- Pane navigation
    {
      key = 'LeftArrow',
      mods = 'CTRL|SHIFT',
      action = act.ActivatePaneDirection 'Left',
    },
    {
      key = 'RightArrow',
      mods = 'CTRL|SHIFT',
      action = act.ActivatePaneDirection 'Right',
    },
    {
      key = 'UpArrow',
      mods = 'CTRL|SHIFT',
      action = act.ActivatePaneDirection 'Up',
    },
    {
      key = 'DownArrow',
      mods = 'CTRL|SHIFT',
      action = act.ActivatePaneDirection 'Down',
    },
    
    -- Pane resizing
    {
      key = 'LeftArrow',
      mods = 'CTRL|ALT',
      action = act.AdjustPaneSize { 'Left', 5 },
    },
    {
      key = 'RightArrow',
      mods = 'CTRL|ALT',
      action = act.AdjustPaneSize { 'Right', 5 },
    },
    {
      key = 'UpArrow',
      mods = 'CTRL|ALT',
      action = act.AdjustPaneSize { 'Up', 5 },
    },
    {
      key = 'DownArrow',
      mods = 'CTRL|ALT',
      action = act.AdjustPaneSize { 'Down', 5 },
    },
    
    -- Close pane
    {
      key = 'X',
      mods = 'CTRL|SHIFT',
      action = act.CloseCurrentPane { confirm = true },
    },
    
    -- Font size adjustment
    {
      key = '=',
      mods = 'CTRL',
      action = act.IncreaseFontSize, -- Increase font size
    },
    {
      key = '-',
      mods = 'CTRL',
      action = act.DecreaseFontSize, -- Decrease font size
    },
    {
      key = '0',
      mods = 'CTRL',
      action = act.ResetFontSize, -- Reset font size
    },
    
    -- Scrollback search
    {
      key = 'F',
      mods = 'CTRL|SHIFT',
      action = act.Search { CaseInSensitiveString = '' },
    },
    
    -- Toggle fullscreen
    {
      key = 'F11',
      action = act.ToggleFullScreen,
    },
    
    -- Command palette
    {
      key = 'P',
      mods = 'CTRL|SHIFT',
      action = act.ActivateCommandPalette,
    },
    
    -- Examples of other useful keybindings (commented out):
    
    -- -- Quick select mode (for selecting text/URLs)
    -- {
    --   key = 'Space',
    --   mods = 'CTRL|SHIFT',
    --   action = act.QuickSelect,
    -- },
    
    -- -- Zoom pane (toggle maximizing current pane)
    -- {
    --   key = 'Z',
    --   mods = 'CTRL|SHIFT',
    --   action = act.TogglePaneZoomState,
    -- },
    
    -- -- Move tab position
    -- {
    --   key = 'PageUp',
    --   mods = 'CTRL|SHIFT',
    --   action = act.MoveTabRelative(-1),
    -- },
    -- {
    --   key = 'PageDown',
    --   mods = 'CTRL|SHIFT',
    --   action = act.MoveTabRelative(1),
    -- },
    
    -- -- Activate specific tab by number
    -- {
    --   key = '1',
    --   mods = 'ALT',
    --   action = act.ActivateTab(0),
    -- },
    -- {
    --   key = '2',
    --   mods = 'ALT',
    --   action = act.ActivateTab(1),
    -- },
    -- -- ... continue for tabs 3-9
    
    -- -- Send specific keys to terminal
    -- {
    --   key = 'Enter',
    --   mods = 'CTRL',
    --   action = act.SendKey { key = 'Enter', mods = 'CTRL' },
    -- },
  },
}