#!/usr/bin/env bash

# Main initialization script for the modular alias system
init_aliases() {
    local script_dir
    local dotfiles_dir
    local alias_dir
    local core_dir
    
    # Use the dotfiles directory passed from .zshrc or detect it
    if [[ -n "$DOTFILES_DIR" ]]; then
        dotfiles_dir="$DOTFILES_DIR"
    else
        # Fallback detection
        if [[ -n "${BASH_SOURCE[0]}" ]]; then
            script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
        elif [[ -n "${(%):-%N}" ]]; then
            script_dir="$(cd "$(dirname "${(%):-%N}")" && pwd)"
        else
            script_dir="$(cd "$(dirname "$0")" && pwd)"
        fi
        dotfiles_dir="$(dirname "$script_dir")"
    fi
    
    alias_dir="$dotfiles_dir/alias"
    core_dir="$dotfiles_dir/core"
    
    # Source utilities first
    if [[ -f "$core_dir/utils.sh" ]]; then
        source "$core_dir/utils.sh"
    else
        echo "ERROR: utils.sh not found in $core_dir"
        return 1
    fi
    
    # Source core alias functions
    if [[ -f "$core_dir/aliases.sh" ]]; then
        source "$core_dir/aliases.sh"
    else
        log_error "aliases.sh not found in $core_dir"
        return 1
    fi
    
    # Source ZSH configuration
    if [[ -f "$core_dir/zsh-config.sh" ]]; then
        source "$core_dir/zsh-config.sh"
    else
        log_warn "zsh-config.sh not found in $core_dir"
    fi
    
    # Source all alias files
    if [[ -d "$alias_dir" ]]; then
        local alias_count=0
        for alias_file in "$alias_dir"/*.sh; do
            if [[ -f "$alias_file" ]]; then
                source "$alias_file"
                ((alias_count++))
            fi
        done
        log_success "Loaded $alias_count alias files"
    else
        log_warn "Alias directory not found: $alias_dir"
    fi
    
    # Create help alias
    alias help_aliases='show_alias_help'
    
    log_info "Alias system initialized. Type 'help_aliases' to see available aliases."
}

# Initialize the system
init_aliases