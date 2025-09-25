# Dotfiles

A modular dotfiles system with GNU Stow package management for consistent development environments.

## Quick Start

### New Machine Setup
```bash
curl -sSL https://raw.githubusercontent.com/remcostoeten/dot_files/main/setup-new-machine | bash
```

### Manual Setup
```bash
git clone https://github.com/remcostoeten/dot_files.git ~/.config/dot_files
cd ~/.config/dot_files
./setup-new-machine
```

## Features

- **Stow-managed packages** for terminal configurations (WezTerm, Ghostty)
- **Shell configuration** with organized aliases and utilities  
- **Custom scripts** for development workflow
- **Modular architecture** with clear separation of concerns
- **Automatic conflict resolution** during installation

## Directory Structure

```
~/.config/dot_files/
├── packages/          # Stow-managed configurations
│   ├── wezterm/       # Terminal emulator config
│   ├── ghostty/       # Alternative terminal config
│   ├── zsh/           # Shell configuration
│   └── git/           # Git configuration
├── bin/               # Custom executable scripts
├── alias/             # Shell aliases by category
├── core/              # Dotfiles infrastructure
├── scripts/           # Installation and setup scripts
├── _docs/             # Documentation
└── stow               # Package management script
```

## Package Management

```bash
# Install packages
./stow install wezterm ghostty
./stow essential                # Install core packages

# Manage packages
./stow list                     # Show package status
./stow remove package_name      # Remove package
./stow backup                   # Backup existing configs
```

## Dotfiles Manager

An interactive command-line tool for managing your entire dotfiles ecosystem:

```bash
dotfiles                        # Launch interactive manager
dotfiles --help                 # Show usage information
```

### Features

- **📜 Script Management** - View, execute, and create scripts with templates
- **⚙️ Configuration Management** - Edit dotfiles and manage aliases
- **🔗 Symlink Management** - Create and maintain symbolic links  
- **📦 Package Tools** - Install and manage development tools

### Script Management

The manager organizes scripts into three categories:

1. **Standalone Scripts** (`.sh` files) - Single-purpose shell scripts
2. **Complex Tools** (directories with `*-logic` files) - Multi-component tools
3. **Binary Commands** (executables in `bin/`) - Direct CLI tools

Generate new scripts with:
```bash
generate-script                 # Interactive script generator
```

### Navigation

- Use numbers (1-9) to select menu items
- Press `q` to quit, `h` for help, `b` to go back
- All menus support context-sensitive help

### Extensibility

Add custom modules in `scripts/dotfiles-manager/modules/` to extend functionality:

```bash
# Example module registration
registerFeature "main-custom" "myCustomFunction" "My Custom Feature"
```

## Documentation

- [New Machine Setup](_docs/new-machine-setup.md) - Complete installation guide
- [Stow Management](_docs/stow-management.md) - Package management documentation

## Directory Overview

- **packages/** - Stow-managed application configurations
- **bin/** - Custom command-line tools and utilities
- **alias/** - Shell aliases organized by category (dev, git, system)
- **core/** - Dotfiles building blocks (colors, functions, utilities)
- **scripts/** - Installation and maintenance scripts