# Load dotfiles alias system
DOTFILES_DIR="$HOME/.config/dot_files"

if [[ -f "$DOTFILES_DIR/core/init.sh" ]]; then
    source "$DOTFILES_DIR/core/init.sh"
else
    echo "Warning: Could not find dotfiles init script at $DOTFILES_DIR/core/init.sh"
fi