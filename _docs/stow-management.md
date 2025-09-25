# 🏠 Dotfiles - Stow-Managed Configuration

A clean, modular dotfiles setup using GNU Stow for symlink management.

## 📁 Structure

```
~/.config/dot_files/
├── stow*                    # Management script
├── README-STOW.md          # This file  
├── backup/                 # Auto-generated config backups
├── stow.log               # Installation log
│
├── packages/              # 🎯 STOW PACKAGES
│   ├── wezterm/           # WezTerm terminal emulator
│   │   ├── .config/wezterm/
│   │   │   ├── wezterm.lua    # Main config
│   │   │   ├── modules/       # Modular architecture
│   │   │   │   ├── font.lua
│   │   │   │   ├── layout.lua
│   │   │   │   ├── keys.lua
│   │   │   │   └── themes.lua
│   │   │   └── README.md
│   │   └── bin/               # WezTerm utilities
│   │
│   ├── ghostty/           # Ghostty terminal emulator
│   │   └── .config/ghostty/
│   │       └── config     # Main config file
│   │
│   ├── zsh/               # Zsh shell configuration
│   │   ├── .zshrc         # Main zsh config
│   │   ├── alias/         # Alias definitions
│   │   ├── core/          # Core shell utilities
│   │   └── bin/           # Custom scripts
│   │
│   ├── git/               # Git configuration
│   │   └── .gitconfig     # Git config and aliases
│   │
│   ├── nvim/              # Neovim configuration (future)
│   │   └── .config/nvim/
│   │
│   └── tmux/              # Tmux configuration (future)
│       └── .tmux.conf
│
├── bin/                   # 🔧 EXECUTABLE SCRIPTS
│   ├── docker-manager     # Docker management utility
│   └── generate-script    # Interactive script generator
│
├── alias/                 # 📝 SHELL ALIASES (loaded by dotfiles)
│   ├── dev.sh             # Development aliases
│   ├── git.sh             # Git shortcuts
│   ├── system.sh          # System utilities
│   └── fzf.sh             # Fuzzy finder integrations
│
├── core/                  # ⚡ DOTFILES BUILDING BLOCKS
│   ├── init.sh            # Initialization logic
│   ├── utils.sh           # Utility functions
│   ├── aliases.sh         # Alias loader
│   └── zsh-config.sh      # Zsh configuration
│
├── scripts/               # 🛠️ INSTALLATION & UTILITIES
│   ├── bootstrap.sh       # Main installation script
│   ├── install-*.sh       # Dependency installers
│   └── [other tools]/     # Script generation system
│
└── legacy/                # 🗂️ ARCHIVE
    └── tmp/               # Temporary files
```

## 🚀 Quick Start

### Install Essential Packages
```bash
cd ~/.config/dot_files
./stow essential           # Installs zsh, git, wezterm
```

## 🆕 New Machine Setup

### One-Line Installation
```bash
curl -sSL https://raw.githubusercontent.com/remcostoeten/dot_files/main/setup-new-machine | bash
```

### Manual Setup
```bash
git clone https://github.com/remcostoeten/dot_files.git ~/.config/dot_files
cd ~/.config/dot_files
./setup-new-machine
```

See [SETUP.md](SETUP.md) for complete installation guide.

### Install Specific Packages
```bash
./stow install wezterm ghostty    # Install terminal configs
./stow install zsh                # Install shell config
./stow install git                # Install git config
```

### List Available Packages
```bash
./stow list
```

## 📖 Usage

### Management Commands
```bash
./stow install [packages...]     # Install (stow) packages
./stow remove [packages...]      # Remove (unstow) packages  
./stow reinstall [packages...]   # Remove and reinstall
./stow list                      # Show package status
./stow backup                    # Backup existing configs
./stow clean                     # Remove broken symlinks
./stow help                      # Show detailed help
```

### Package Status
- 🟢 **installed** - All files properly symlinked
- 🟡 **partial** - Some files symlinked, some missing
- 🔴 **not_installed** - No files symlinked
- 🔴 **missing** - Package directory doesn't exist

## 📁 Directory Explanation

### **packages/** - Stow-Managed Configurations
These are application configurations managed by GNU Stow. Each package contains dotfiles that get symlinked to your home directory.

### **bin/** - Executable Scripts  
Custom command-line tools and utilities that you run directly. These are in your PATH.

### **alias/** - Shell Aliases
Alias definitions organized by category (dev, git, system, etc.). These get loaded by your shell configuration.

### **core/** - Dotfiles Building Blocks
Core functionality that powers your dotfiles system:
- Colors, themes, utility functions
- Initialization and configuration logic
- Shell setup and customization

### **scripts/** - Installation & Utilities
Scripts for setting up and managing your dotfiles environment.

### **legacy/** - Archive
Old or temporary files that aren't actively used.

---

## 🎯 Package Details

### WezTerm (`wezterm/`)
- **Modular architecture** with separate font, layout, keys, and themes modules
- **Theme toggling** between Catppuccin Mocha and Pumpkin Spice (F12)
- **Comprehensive keybindings** with pane management
- **JetBrains Mono font** with ligatures and proper spacing
- **95% opacity** and borderless window

### Ghostty (`ghostty/`)
- **Catppuccin Mocha theme** matching WezTerm
- **JetBrains Mono font** consistency
- **95% opacity** with blur effects
- **Standard terminal keybindings**

### Zsh (`zsh/`)
- **Comprehensive aliases** organized by category
- **Development utilities** and shortcuts
- **Custom functions** for productivity
- **Modular structure** with separate alias files

### Git (`git/`)
- **Useful aliases** for common Git operations
- **Better diff and log formatting**
- **Signing configuration** ready

## 🔧 Customization

### Adding New Packages
1. Create package directory: `mkdir packages/new_package/`
2. Add files in target structure: `packages/new_package/.config/app/config`
3. Update `AVAILABLE_PACKAGES` in the `stow` script
4. Install: `./stow install new_package`

### Modifying Configs
1. Edit files in package directories: `vim packages/wezterm/.config/wezterm/modules/font.lua`
2. Changes take effect immediately (configs are symlinked)
3. For WezTerm: `Ctrl+Shift+R` to reload

### Safe Experimentation
```bash
# Backup before making changes
./stow backup

# Make your changes, then test
./stow reinstall package_name

# If something breaks, restore from backup
```

## 🛟 Troubleshooting

### Conflicts During Installation
```bash
# Backup existing configs first
./stow backup

# Remove conflicting files manually or move them
mv ~/.config/wezterm ~/.config/wezterm.backup

# Then install
./stow install wezterm
```

### Broken Symlinks
```bash
# Clean up automatically
./stow clean
```

### Package Won't Install
```bash
# Check what's conflicting
stow -n -v wezterm  # Dry run with verbose output

# Check package status
./stow list
```

### Reset Everything
```bash
# Remove all packages
./stow remove wezterm ghostty zsh git

# Clean broken links
./stow clean

# Fresh install
./stow essential
```

## 🔗 Dependencies

- **GNU Stow** (`sudo apt install stow`)
- **Zsh** (for shell config)
- **Git** (for git config)
- **WezTerm** (for terminal config)
- **Ghostty** (optional, for Ghostty config)

## 📝 Logs

All stow operations are logged to `stow.log` with timestamps for troubleshooting.

---

**Happy dotfiling!** 🎉

For detailed WezTerm configuration info, see: `wezterm/README.md`