#!/usr/bin/env bash

# ZSH Configuration and Plugin Management

# Add dotfiles bin directory to PATH
if [[ -n "$DOTFILES_DIR" && -d "$DOTFILES_DIR/bin" ]]; then
    export PATH="$DOTFILES_DIR/bin:$PATH"
fi

setup_zsh_plugins() {
    # Source zsh-autosuggestions if available
    if [[ -f ~/.oh-my-zsh/custom/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
        source ~/.oh-my-zsh/custom/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
        
        # Configure autosuggestions
        # Accept suggestions with Ctrl+Space or Right Arrow
        bindkey '^ ' autosuggest-accept  # Ctrl+Space
        bindkey '^[[C' forward-char      # Right Arrow moves cursor forward
        
        # Configure suggestion color (subtle gray)
        export ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#666666'
        
        # Configure suggestion strategy (history then completion)
        export ZSH_AUTOSUGGEST_STRATEGY=(history completion)
        
        # Configure buffer max size
        export ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=20
        
        if typeset -f log_success > /dev/null 2>&1; then
            log_success "zsh-autosuggestions loaded and configured"
        else
            echo "[SUCCESS] zsh-autosuggestions loaded and configured"
        fi
    else
        if typeset -f log_warn > /dev/null 2>&1; then
            log_warn "zsh-autosuggestions not found"
        else
            echo "[WARN] zsh-autosuggestions not found"
        fi
    fi
}

# Initialize ZSH plugins
setup_zsh_plugins