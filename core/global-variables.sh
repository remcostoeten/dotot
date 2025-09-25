#!/usr/bin/env bash
# Global Variables for Dotfiles System
# 
# This file establishes the canonical environment variables used throughout
# the dotfiles repository. Variables are exported idempotently, allowing
# user overrides while providing sensible defaults.
#
# Usage: source this file or include via core/init.sh

set -euo pipefail

# Helper function for idempotent variable exports
function _export_var() {
    local name="$1" value="$2"
    # Zsh-compatible indirect variable expansion
    if [[ -n "$ZSH_VERSION" ]]; then
        if [[ -z "${(P)name:-}" ]]; then
            export "$name"="$value"
        fi
    else
        # Bash version
        if [[ -z "${!name:-}" ]]; then
            export "$name"="$value"
        fi
    fi
}

# Helper function for directory validation
function _validate_dir() {
    local name="$1" path="$2"
    if [ ! -d "$path" ]; then
        echo "Warning: $name directory does not exist: $path" >&2
        return 1
    fi
    return 0
}

# Determine DOTFILES root directory
# Priority: existing $DOTFILES > git root > script directory fallback
if [ -z "${DOTFILES:-}" ]; then
    if git rev-parse --show-toplevel >/dev/null 2>&1; then
        DOTFILES="$(git rev-parse --show-toplevel)"
    else
        # Fallback: assume this script is in core/ subdirectory
        if [[ -n "$ZSH_VERSION" ]]; then
            # Zsh: use %x for script path
            DOTFILES="$(cd "$(dirname "${(%):-%x}")/.." && pwd)"
        else
            # Bash: use BASH_SOURCE
            DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
        fi
    fi
    export DOTFILES
fi

# Backward compatibility: support DOTFILES_DIR if DOTFILES not set
if [ -z "${DOTFILES:-}" ] && [ -n "${DOTFILES_DIR:-}" ]; then
    export DOTFILES="$DOTFILES_DIR"
fi

# Core directory structure variables
_export_var CFG       "$DOTFILES/core"
_export_var BIN       "$DOTFILES/bin" 
_export_var SCRIPTS   "$DOTFILES/scripts"
_export_var PACKAGES  "$DOTFILES/packages"

# Additional convenience variables
_export_var LOGS      "$DOTFILES/.logs"
_export_var DOCS      "$DOTFILES/_docs"  
_export_var TMP       "$DOTFILES/tmp"

# Validate critical directories exist
_validate_dir "DOTFILES" "$DOTFILES" || true
_validate_dir "CFG" "$CFG" || true

# Add bin directory to PATH if it exists and isn't already there
if [[ -d "$BIN" && ":$PATH:" != *":$BIN:"* ]]; then
    export PATH="$BIN:$PATH"
fi

# Clean up helper functions
unset -f _export_var _validate_dir

# Export a flag to indicate this file has been sourced
export DOTFILES_GLOBAL_VARS_LOADED=1