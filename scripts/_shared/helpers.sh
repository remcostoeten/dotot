#!/usr/bin/env bash

# Shared Helper Library for Scripts
# This library provides common utilities for all scripts in the architecture

set -euo pipefail

# Determine the dotfiles directory relative to this script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$(cd "$SCRIPT_DIR/../../" && pwd)"

# Source the existing utility functions from core
if [[ -f "$DOTFILES_DIR/core/utils.sh" ]]; then
    source "$DOTFILES_DIR/core/utils.sh"
else
    # Fallback color functions if core/utils.sh is not available
    red() { echo -e "\033[31m$*\033[0m"; }
    green() { echo -e "\033[32m$*\033[0m"; }
    yellow() { echo -e "\033[33m$*\033[0m"; }
    blue() { echo -e "\033[34m$*\033[0m"; }
    cyan() { echo -e "\033[36m$*\033[0m"; }
    bold() { echo -e "\033[1m$*\033[0m"; }
    
    log_info() { echo "$(blue "[INFO]") $*"; }
    log_warn() { echo "$(yellow "[WARN]") $*"; }
    log_error() { echo "$(red "[ERROR]") $*"; }
    log_success() { echo "$(green "[SUCCESS]") $*"; }
fi

# Enhanced helper functions for script architecture

function check_dependency() {
    local cmd="$1"
    local package="${2:-$1}"
    
    if ! command -v "$cmd" &> /dev/null; then
        log_error "Required dependency '$cmd' is not installed."
        log_info "Install it with: sudo apt install $package"
        return 1
    fi
    return 0
}

function print_help() {
    local script_name="$1"
    local description="$2"
    local usage="$3"
    shift 3
    local commands=("$@")
    
    echo ""
    echo "╭─────────────────────────────────────────────────────────────────╮"
    echo "│                    $(tput bold)$(tput setaf 6)$script_name$(tput sgr0)                     │"
    echo "╰─────────────────────────────────────────────────────────────────╯"
    echo ""
    echo "$(tput setaf 4)Description:$(tput sgr0) $description"
    echo ""
    echo "$(tput setaf 4)Usage:$(tput sgr0) $usage"
    echo ""
    
    if [[ ${#commands[@]} -gt 0 ]]; then
        echo "$(tput setaf 4)Commands:$(tput sgr0)"
        for cmd in "${commands[@]}"; do
            echo "  $cmd"
        done
        echo ""
    fi
}

function parse_json_config() {
    local config_file="$1"
    local key="$2"
    local default_value="${3:-}"
    
    if [[ ! -f "$config_file" ]]; then
        if [[ -n "$default_value" ]]; then
            echo "$default_value"
            return 0
        else
            log_error "Config file not found: $config_file"
            return 1
        fi
    fi
    
    if ! check_dependency "jq" "jq"; then
        if [[ -n "$default_value" ]]; then
            log_warn "jq not available, using default value: $default_value"
            echo "$default_value"
            return 0
        else
            return 1
        fi
    fi
    
    local value
    value=$(jq -r ".$key // empty" "$config_file" 2>/dev/null)
    
    if [[ -z "$value" || "$value" == "null" ]]; then
        if [[ -n "$default_value" ]]; then
            echo "$default_value"
        else
            log_error "Key '$key' not found in config file: $config_file"
            return 1
        fi
    else
        echo "$value"
    fi
}

function create_config_template() {
    local config_file="$1"
    local template="$2"
    
    if [[ -f "$config_file" ]]; then
        log_warn "Config file already exists: $config_file"
        return 0
    fi
    
    local config_dir=$(dirname "$config_file")
    mkdir -p "$config_dir"
    
    echo "$template" > "$config_file"
    log_success "Created config template: $config_file"
}

function validate_script_name() {
    local name="$1"
    
    if [[ ! "$name" =~ ^[a-z0-9-]+$ ]]; then
        log_error "Script name must contain only lowercase letters, numbers, and hyphens"
        return 1
    fi
    
    if [[ ${#name} -gt 30 ]]; then
        log_error "Script name must be 30 characters or less"
        return 1
    fi
    
    return 0
}

function validate_bin_name() {
    local name="$1"
    
    if [[ ! "$name" =~ ^[a-z0-9-]+$ ]]; then
        log_error "Bin name must contain only lowercase letters, numbers, and hyphens"
        return 1
    fi
    
    if [[ ${#name} -gt 20 ]]; then
        log_error "Bin name must be 20 characters or less"
        return 1
    fi
    
    if command -v "$name" &> /dev/null; then
        log_warn "Command '$name' already exists in PATH"
        read -p "Continue anyway? [y/N] " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            return 1
        fi
    fi
    
    return 0
}

function prompt_user() {
    local prompt="$1"
    local default="${2:-}"
    local validation_func="${3:-}"
    
    while true; do
        if [[ -n "$default" ]]; then
            read -p "$prompt [$default]: " -r input
            input="${input:-$default}"
        else
            read -p "$prompt: " -r input
        fi
        
        if [[ -z "$input" ]]; then
            log_error "Input cannot be empty"
            continue
        fi
        
        if [[ -n "$validation_func" ]] && ! "$validation_func" "$input"; then
            continue
        fi
        
        echo "$input"
        break
    done
}

function prompt_yes_no() {
    local prompt="$1"
    local default="${2:-n}"
    
    local default_display
    case "$default" in
        y|Y) default_display="Y/n" ;;
        *) default_display="y/N" ;;
    esac
    
    while true; do
        read -p "$prompt [$default_display]: " -n 1 -r
        echo
        
        if [[ -z "$REPLY" ]]; then
            REPLY="$default"
        fi
        
        case "$REPLY" in
            y|Y) return 0 ;;
            n|N) return 1 ;;
            *) log_error "Please answer y or n" ;;
        esac
    done
}

# Export functions for use in other scripts
export -f check_dependency print_help parse_json_config create_config_template
export -f validate_script_name validate_bin_name prompt_user prompt_yes_no