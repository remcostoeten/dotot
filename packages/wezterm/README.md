# WezTerm Configuration

A modular, aesthetic WezTerm configuration with theme switching, background images, and custom keybindings.

## 🎨 Features

- **Modular Architecture**: Clean separation of concerns with dedicated modules
- **Theme System**: Easy theme switching with environment variables
- **Background Images**: Theme-specific backgrounds with toggle capability
- **Custom Keybindings**: Intuitive pane and tab management
- **Font Fallbacks**: Multiple font options with configurable sizing
- **Aesthetic Design**: Generous padding, clean UI, and smooth animations

## 📁 Project Structure

```
wezterm/
├── .config/wezterm/
│   ├── wezterm.lua              # Main configuration file
│   ├── modules/                 # Configuration modules
│   │   ├── init.lua            # Module orchestrator
│   │   ├── theme.lua           # Theme loader
│   │   ├── aesthetics.lua      # UI and visual settings
│   │   ├── fonts.lua           # Font configuration
│   │   ├── background.lua      # Background image handling
│   │   └── keys.lua            # Keybinding definitions
│   ├── themes/                 # Color schemes
│   │   ├── cozy-candy.lua      # Cozy purple/pink theme
│   │   └── warm-pumpkin.lua    # Autumn orange/brown theme
│   └── images/                 # Background images
│       ├── kitty/              # Imported from Kitty config
│       └── pumpkin-gradient.png # Generated gradient
├── bin/
│   └── wez-theme               # Theme switching script
└── README.md                   # This file
```

## 🚀 Installation

1. **Clone/Link Configuration**:
   ```bash
   # This is already set up in your dot_files
   ln -sf ~/.config/dot_files/wezterm/.config/wezterm ~/.config/wezterm
   ```

2. **Add Theme Switcher to PATH**:
   ```bash
   # Add to your shell profile (.zshrc/.bashrc)
   export PATH="$HOME/.config/dot_files/wezterm/bin:$PATH"
   ```

3. **Install Nerd Fonts** (recommended):
   ```bash
   # Download and install JetBrains Mono Nerd Font
   wget https://github.com/ryanoasis/nerd-fonts/releases/download/v3.0.2/JetBrainsMono.zip
   unzip JetBrainsMono.zip -d ~/.local/share/fonts/
   fc-cache -fv
   ```

## 🎯 Theme Switching

### Using the Theme Switcher Script

```bash
# Show current theme
wez-theme

# List available themes
wez-theme --list

# Switch to a specific theme
wez-theme cozy-candy
wez-theme warm-pumpkin

# Toggle background images
wez-theme --bg-off    # Disable backgrounds
wez-theme --bg-on     # Enable backgrounds

# Show help
wez-theme --help
```

### Manual Theme Switching

Set environment variable and restart WezTerm:

```bash
# In your shell profile (.zshrc/.bashrc)
export WEZTHEME="warm-pumpkin"
export WEZTERM_BG_ENABLED="true"  # Optional: control background images
```

### Available Themes

- **cozy-candy**: Purple/pink theme with soft colors
- **warm-pumpkin**: Autumn-inspired orange/brown theme

## ⌨️ Keybindings

### Pane Management
- `Ctrl + Space`: Split pane right
- `Ctrl + Shift + Space`: Split pane below
- `Ctrl + ` ` `: Cycle through panes
- `Ctrl + Shift + X`: Close current pane
- `Ctrl + Shift + Z`: Toggle pane zoom

### Tab Management
- `Ctrl + Tab`: Next tab
- `Ctrl + Shift + Tab`: Previous tab
- `Ctrl + W`: Close current tab
- `Ctrl + Q`: Quit application
- `Ctrl + Shift + T`: New tab
- `Ctrl + 1-9`: Jump to tab 1-9

### Additional Shortcuts
- `Ctrl + Shift + C`: Copy mode
- `Ctrl + Shift + V`: Paste
- `Ctrl + Shift + F`: Search
- `F11`: Toggle fullscreen
- `Ctrl + =`: Increase font size
- `Ctrl + -`: Decrease font size
- `Ctrl + 0`: Reset font size

## 🎨 Customization

### Adding New Themes

1. Create a new theme file in `themes/`:
   ```lua
   -- themes/my-theme.lua
   local theme = {}
   
   theme.colors = {
     foreground = '#ffffff',
     background = '#000000',
     -- ... more colors
   }
   
   theme.background_image = 'images/my-background.png'
   theme.name = 'My Theme'
   theme.description = 'My custom theme'
   
   return theme
   ```

2. Update the theme loader in `modules/theme.lua`:
   ```lua
   local available_themes = {
     'cozy-candy',
     'warm-pumpkin',
     'my-theme',  -- Add your theme here
   }
   ```

3. Update the theme switcher script:
   ```bash
   THEMES=("cozy-candy" "warm-pumpkin" "my-theme")
   ```

### Font Configuration

Adjust font settings in `modules/fonts.lua`:

```lua
-- Change default size
return 14.0 -- instead of 13.0

-- Add new font families
local font_families = {
  'Your Preferred Font',
  'JetBrainsMono Nerd Font',
  -- ... existing fonts
}
```

Or use environment variable:
```bash
export WEZFONT_SIZE=14
```

### Background Images

Add new background images to `images/` directory and reference them in theme files:

```lua
theme.background_image = 'images/my-background.png'
```

## 🐛 Troubleshooting

### Configuration Validation

```bash
# Check configuration syntax
wezterm cli check-config
```

### Debug Information

```bash
# Show WezTerm information
wezterm --version
wezterm cli list-fonts

# Check current theme
echo $WEZTHEME
echo $WEZTERM_BG_ENABLED
```

### Common Issues

1. **Theme not loading**: Check that `WEZTHEME` environment variable is set
2. **Background not showing**: Verify image path and `WEZTERM_BG_ENABLED=true`
3. **Fonts not working**: Install Nerd Fonts and run `fc-cache -fv`
4. **Keybindings not working**: Check for conflicts with system shortcuts

## 🔄 Stow Integration

If using GNU Stow:

```bash
# From dot_files directory
stow wezterm

# To remove
stow -D wezterm
```

## 📝 Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `WEZTHEME` | Active theme name | `cozy-candy` |
| `WEZTERM_BG_ENABLED` | Enable background images | `true` |
| `WEZFONT_SIZE` | Font size | `13` |

## 🤝 Contributing

To add new themes or features:

1. Follow the modular architecture
2. Test with `wezterm cli check-config`
3. Update documentation
4. Ensure compatibility with existing themes

## 📄 License

Part of personal dotfiles configuration.