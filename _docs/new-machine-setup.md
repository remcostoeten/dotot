# 🚀 New Machine Setup

Quick setup guide for deploying this dotfiles system on a fresh machine.

## ⚡ One-Line Setup

### Option 1: Direct Script Execution (Recommended)
```bash
curl -sSL https://raw.githubusercontent.com/remcostoeten/dot_files/main/setup-new-machine | bash
```

### Option 2: Clone & Setup
```bash
git clone https://github.com/remcostoeten/dot_files.git ~/.config/dot_files
cd ~/.config/dot_files
chmod +x setup-new-machine
./setup-new-machine
```

## 🛠️ What Gets Installed

### 📦 System Dependencies
- **GNU Stow** - Symlink farm manager
- **Git** - Version control
- **Zsh** - Modern shell
- **Curl** - HTTP client
- **Development tools** - Node.js, Python, Docker, etc.

### 🎯 Stow Packages
- **Git configuration** - Aliases and settings
- **Zsh configuration** - Shell setup with custom aliases
- **WezTerm** - Terminal with modular config & theme toggling
- **Ghostty** - Alternative terminal configuration
- **Custom scripts** - docker-manager, generate-script, etc.

### 🔧 Custom Tools
- **`docker-manager`** - Docker management utility
- **`generate-script`** - Interactive script generator
- **Development aliases** - Organized by category (dev, git, system)

## 🎨 Features You Get

### WezTerm Terminal
- 🎭 **Theme toggling** with F12 (Catppuccin ⟷ Pumpkin Spice)
- 🔤 **JetBrains Mono font** with ligatures
- 🪟 **95% opacity**, borderless window
- ⌨️ **Comprehensive keybindings** for pane management

### Shell Experience  
- 📝 **Smart aliases** organized by category
- 🔧 **Development shortcuts** for common tasks
- 🐳 **Docker utilities** for container management
- 🎯 **Git aliases** for efficient version control

### Development Environment
- 📁 **Organized workspace** (`~/dev`, `~/sandbox`, `~/tmp`)
- 🛠️ **Modern CLI tools** (ripgrep, fzf, bat, eza)
- 🚀 **Script generation system** for rapid development

## 🔍 Verification

After setup, verify everything works:

```bash
# Check Stow packages
cd ~/.config/dot_files
./stow list

# Test custom scripts
docker-manager help
generate-script help

# Test WezTerm theme toggling (if WezTerm is installed)
# Press F12 in WezTerm to toggle themes
```

## 🛟 Troubleshooting

### If setup fails:
```bash
# Check what went wrong
cd ~/.config/dot_files
tail -n 20 ~/.config/dotfiles/.logs/bootstrap.log

# Manual package installation
./stow backup           # Backup existing configs
./stow install git      # Install specific package
./stow list            # Check status
```

### If conflicts occur:
```bash
# The setup script automatically handles most conflicts
# But you can manually resolve them:
mv ~/.zshrc ~/.zshrc.backup          # Backup conflicting file
./stow install zsh                   # Retry installation
```

### If shell integration doesn't work:
```bash
# Manually add to ~/.zshrc
export DOTFILES="$HOME/.config/dot_files"
export PATH="$DOTFILES/bin:$PATH"
source "$DOTFILES/core/init.sh"

# Then restart terminal
```

## 🎯 Quick Customization

### Add new aliases:
```bash
# Edit category files
vim ~/.config/dot_files/alias/dev.sh      # Development aliases
vim ~/.config/dot_files/alias/git.sh      # Git shortcuts
vim ~/.config/dot_files/alias/system.sh   # System utilities
```

### Modify WezTerm:
```bash
# Edit modular config
vim ~/.config/dot_files/packages/wezterm/.config/wezterm/modules/font.lua
vim ~/.config/dot_files/packages/wezterm/.config/wezterm/modules/themes.lua
# Press Ctrl+Shift+R in WezTerm to reload
```

### Add new Stow package:
```bash
cd ~/.config/dot_files
mkdir -p packages/new-app/.config/new-app
# Add your config files
./stow install new-app
```

## 📚 Directory Structure After Setup

```
~/.config/dot_files/
├── packages/          # Stow packages (symlinked configs)
├── bin/              # Custom executable scripts
├── alias/            # Shell aliases by category
├── core/             # Dotfiles infrastructure
├── scripts/          # Installation utilities
└── stow*             # Package management script
```

## 🎉 You're All Set!

Your development environment is now configured with:
- ✅ Modern terminal setup
- ✅ Efficient development aliases
- ✅ Git configuration
- ✅ Custom tools and scripts
- ✅ Easy management with Stow

**Happy coding!** 🚀