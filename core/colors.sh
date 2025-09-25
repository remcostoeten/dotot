#!/usr/bin/env bash
# Color Helper Functions
# 
# Provides a functional API for consistent terminal color output.
# Functions return colored text without trailing newlines for flexibility.
#
# Usage: 
#   echo "$(red 'Error message')"
#   printf "%s\n" "$(green 'Success message')"

set -euo pipefail

# ANSI color codes
readonly _COLOR_RED='\033[0;31m'
readonly _COLOR_GREEN='\033[0;32m'
readonly _COLOR_YELLOW='\033[1;33m'
readonly _COLOR_BLUE='\033[0;34m'
readonly _COLOR_MAGENTA='\033[0;35m'
readonly _COLOR_CYAN='\033[0;36m'
readonly _COLOR_WHITE='\033[0;37m'
readonly _COLOR_GRAY='\033[0;90m'

# Style codes
readonly _STYLE_BOLD='\033[1m'
readonly _STYLE_DIM='\033[2m'
readonly _STYLE_ITALIC='\033[3m'
readonly _STYLE_UNDERLINE='\033[4m'
readonly _STYLE_BLINK='\033[5m'
readonly _STYLE_REVERSE='\033[7m'
readonly _STYLE_STRIKETHROUGH='\033[9m'

# Reset code
readonly _COLOR_RESET='\033[0m'

# Core color wrapping function
function _color_wrap() {
    local color_code="$1"
    shift
    printf "%b%s%b" "$color_code" "$*" "$_COLOR_RESET"
}

# Basic color functions
function red() {
    _color_wrap "$_COLOR_RED" "$@"
}

function green() {
    _color_wrap "$_COLOR_GREEN" "$@"
}

function yellow() {
    _color_wrap "$_COLOR_YELLOW" "$@"
}

function blue() {
    _color_wrap "$_COLOR_BLUE" "$@"
}

function magenta() {
    _color_wrap "$_COLOR_MAGENTA" "$@"
}

function cyan() {
    _color_wrap "$_COLOR_CYAN" "$@"
}

function white() {
    _color_wrap "$_COLOR_WHITE" "$@"
}

function gray() {
    _color_wrap "$_COLOR_GRAY" "$@"
}

# Style functions
function bold() {
    _color_wrap "$_STYLE_BOLD" "$@"
}

function dim() {
    _color_wrap "$_STYLE_DIM" "$@"
}

function italic() {
    _color_wrap "$_STYLE_ITALIC" "$@"
}

function underline() {
    _color_wrap "$_STYLE_UNDERLINE" "$@"
}

function blink() {
    _color_wrap "$_STYLE_BLINK" "$@"
}

function reverse() {
    _color_wrap "$_STYLE_REVERSE" "$@"
}

function strikethrough() {
    _color_wrap "$_STYLE_STRIKETHROUGH" "$@"
}

# Semantic color functions for common use cases
function success() {
    green "[SUCCESS]" && printf " %s" "$@"
}

function error() {
    red "[ERROR]" && printf " %s" "$@"
}

function warning() {
    yellow "[WARNING]" && printf " %s" "$@"
}

function info() {
    blue "[INFO]" && printf " %s" "$@"
}

function debug() {
    gray "[DEBUG]" && printf " %s" "$@"
}

# Combined style functions
function bold_red() {
    _color_wrap "$_STYLE_BOLD$_COLOR_RED" "$@"
}

function bold_green() {
    _color_wrap "$_STYLE_BOLD$_COLOR_GREEN" "$@"
}

function bold_yellow() {
    _color_wrap "$_STYLE_BOLD$_COLOR_YELLOW" "$@"
}

function bold_blue() {
    _color_wrap "$_STYLE_BOLD$_COLOR_BLUE" "$@"
}

# Utility functions
function no_color() {
    # Strip ANSI color codes from input
    printf "%s" "$@" | sed 's/\x1b\[[0-9;]*m//g'
}

function has_color_support() {
    # Check if terminal supports colors
    [ -t 1 ] && [ "${TERM:-}" != "dumb" ] && [ -n "${COLORTERM:-}" -o -n "${TERM_PROGRAM:-}" ]
}

# Conditional color functions (only colorize if terminal supports it)
function cred() {
    if has_color_support; then
        red "$@"
    else
        printf "%s" "$@"
    fi
}

function cgreen() {
    if has_color_support; then
        green "$@"
    else
        printf "%s" "$@"
    fi
}

function cyellow() {
    if has_color_support; then
        yellow "$@"
    else
        printf "%s" "$@"
    fi
}

function cblue() {
    if has_color_support; then
        blue "$@"
    else
        printf "%s" "$@"
    fi
}

# Export a flag to indicate this file has been sourced
export DOTFILES_COLORS_LOADED=1