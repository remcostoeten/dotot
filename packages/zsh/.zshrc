# Load dotfiles alias system
DOTFILES_DIR="$HOME/.config/dot_files"

if [[ -f "$DOTFILES_DIR/core/init.sh" ]]; then
    source "$DOTFILES_DIR/core/init.sh"
else
    echo "Warning: Could not find dotfiles init script at $DOTFILES_DIR/core/init.sh"
fi

# Stow log management aliases
function stow-log() {
    tail -f "$DOTFILES_DIR/.logs/stow.log"
}

function stow-log-view() {
    less "$DOTFILES_DIR/.logs/stow.log"
}

function stow-log-clear() {
    > "$DOTFILES_DIR/.logs/stow.log"
    echo "Stow log cleared"
}

# Alias for the main stow script
alias stow-df="$DOTFILES_DIR/stow"
