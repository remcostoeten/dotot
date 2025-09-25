#!/usr/bin/env bash

# Core alias functions and help system

# Function to show help for all aliases with enhanced formatting
show_alias_help() {
    local dotfiles_dir
    local alias_dir
    
    # Use the same dotfiles directory as init.sh
    if [[ -n "$DOTFILES_DIR" ]]; then
        dotfiles_dir="$DOTFILES_DIR"
    else
        # Fallback: get the dotfiles directory (parent of core directory)
        dotfiles_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
    fi
    alias_dir="$dotfiles_dir/alias"
    
    if [[ ! -d "$alias_dir" ]]; then
        log_error "Alias directory not found: $alias_dir"
        return 1
    fi
    
    # Header with decorative border
    echo ""
    echo "╭─────────────────────────────────────────────────────────────────╮"
    echo "│                    $(tput bold)$(tput setaf 6)Available Aliases$(tput sgr0)                     │"
    echo "╰─────────────────────────────────────────────────────────────────╯"
    echo ""
    
    # Process all .sh files in alias directory
    for file in "$alias_dir"/*.sh; do
        [[ ! -f "$file" ]] && continue
        
        local category=$(basename "$file" .sh | tr '[:lower:]' '[:upper:]')
        local docstring=""
        local -a aliases
        
        # Reset aliases array for each file
        aliases=()
        
        # Collect aliases and docstrings for this specific file
        while IFS= read -r line; do
            if [[ "$line" == *"# DOCSTRING:"* ]]; then
                docstring=$(echo "$line" | sed 's/.*# DOCSTRING: *//')
            elif [[ "$line" == "alias "* ]]; then
                local alias_name=$(echo "$line" | cut -d'=' -f1 | sed 's/alias //')
                local alias_cmd=$(echo "$line" | cut -d'=' -f2- | tr -d "'" | tr -d '"')
                aliases+=("$alias_name|$alias_cmd|$docstring")
                docstring=""
            fi
        done < "$file"
        
        # Display category header
        echo "$(tput setaf 3)┌─$(tput bold) $category $(tput sgr0)$(tput setaf 3)─────────────────────────────────────────────────────────$(tput sgr0)"
        echo "$(tput setaf 3)│$(tput sgr0)"
        
        # Display aliases with proper alignment
        for alias_info in "${aliases[@]}"; do
            IFS='|' read -r alias_name alias_cmd alias_desc <<< "$alias_info"
            if [[ -n "$alias_desc" ]]; then
                printf "$(tput setaf 3)│$(tput sgr0) $(tput setaf 2)%-12s$(tput sgr0) $(tput setaf 6)%-25s$(tput sgr0) $(tput setaf 4)%s$(tput sgr0)\n" "$alias_name" "$alias_cmd" "$alias_desc"
            else
                printf "$(tput setaf 3)│$(tput sgr0) $(tput setaf 2)%-12s$(tput sgr0) $(tput setaf 6)%s$(tput sgr0)\n" "$alias_name" "$alias_cmd"
            fi
        done
        
        echo "$(tput setaf 3)│$(tput sgr0)"
        echo "$(tput setaf 3)└─────────────────────────────────────────────────────────────────$(tput sgr0)"
        echo ""
    done
    
    # Footer
    echo "💡 $(tput setaf 4)Tip: Type any alias name to use it, or 'help_aliases' to see this help again$(tput sgr0)"
    echo ""
}