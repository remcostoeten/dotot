#!/usr/bin/env bash

# Main initialization script for the dotfiles system
# This script loads global variables, colors, and the modular alias system

# Prevent multiple sourcing
if [[ -n "${DOTFILES_INIT_LOADED:-}" ]]; then
    return 0
fi

# Load global variables first (this determines DOTFILES, CFG, etc.)
# Need to determine the script directory to bootstrap the path
if [[ -n "$ZSH_VERSION" ]]; then
    # Zsh: use %x for script path
    _init_script_dir="$(cd "$(dirname "${(%):-%x}")" && pwd)"
elif [[ -n "${BASH_SOURCE[0]}" ]]; then
    # Bash: use BASH_SOURCE
    _init_script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
else
    # Fallback: use $0
    _init_script_dir="$(cd "$(dirname "$0")" && pwd)"
fi

# Source global variables (this will set DOTFILES, CFG, etc.)
source "$_init_script_dir/global-variables.sh"

# Source color functions
source "$CFG/colors.sh"

# Initialize the alias system
init_aliases() {
    local alias_dir
    
    alias_dir="$DOTFILES/alias"
    
    # Source utilities first (colors are now loaded from colors.sh)
    if [[ -f "$CFG/utils.sh" ]]; then
        source "$CFG/utils.sh"
    else
        printf "%s\n" "$(error "utils.sh not found in $CFG")"
        return 1
    fi
    
    # Source core alias functions
    if [[ -f "$CFG/aliases.sh" ]]; then
        source "$CFG/aliases.sh"
    else
        printf "%s\n" "$(error "aliases.sh not found in $CFG")"
        return 1
    fi
    
    # Source ZSH configuration
    if [[ -f "$CFG/zsh-config.sh" ]]; then
        source "$CFG/zsh-config.sh"
    else
        printf "%s\n" "$(warning "zsh-config.sh not found in $CFG")"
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
        printf "%s\n" "$(success "Loaded $alias_count alias files")"
    else
        printf "%s\n" "$(warning "Alias directory not found: $alias_dir")"
    fi
    
    # Create help alias
    alias help_aliases='show_alias_help'
    
    printf "%s\n" "$(info "Alias system initialized. Type 'help_aliases' to see available aliases.")"
}

# Initialize the system
init_aliases

# Clean up temporary variables
unset _init_script_dir

# Mark as loaded
export DOTFILES_INIT_LOADED=1