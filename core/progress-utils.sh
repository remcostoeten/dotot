#!/usr/bin/env bash

# Enhanced Progress Utilities for Installation Scripts
# Provides spinners, progress bars, and live installation feedback

set -euo pipefail

# Spinner characters and animations
SPINNER_CHARS="⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏"
PROGRESS_CHARS="▏▎▍▌▋▊▉█"
DOT_SPINNER="⠄⠆⠇⠋⠙⠸⠰⠠⠰⠸⠙⠋⠇⠆"

# Color codes
readonly COLOR_RESET='\033[0m'
readonly COLOR_RED='\033[31m'
readonly COLOR_GREEN='\033[32m'
readonly COLOR_YELLOW='\033[33m'
readonly COLOR_BLUE='\033[34m'
readonly COLOR_MAGENTA='\033[35m'
readonly COLOR_CYAN='\033[36m'
readonly COLOR_BOLD='\033[1m'
readonly COLOR_DIM='\033[2m'

# Global variables for spinner management
SPINNER_PID=""
PROGRESS_LOG=""

# Cleanup function
cleanup_spinner() {
    if [[ -n "$SPINNER_PID" ]] && kill -0 "$SPINNER_PID" 2>/dev/null; then
        kill "$SPINNER_PID" 2>/dev/null || true
        wait "$SPINNER_PID" 2>/dev/null || true
    fi
    printf "\r\033[K"  # Clear the line
}

# Trap to ensure spinner cleanup
trap cleanup_spinner EXIT INT TERM

# Show a spinner with a message
function show_spinner() {
    local message="$1"
    local delay=0.1
    local i=0
    
    while true; do
        local char=${SPINNER_CHARS:i++%${#SPINNER_CHARS}:1}
        printf "\r${COLOR_CYAN}%s${COLOR_RESET} %s" "$char" "$message"
        sleep "$delay"
    done
}

# Start a spinner in the background
function start_spinner() {
    local message="$1"
    cleanup_spinner  # Clean up any existing spinner
    show_spinner "$message" &
    SPINNER_PID=$!
}

# Stop the spinner and show result
function stop_spinner() {
    local success="${1:-true}"
    local message="${2:-}"
    
    cleanup_spinner
    
    if [[ "$success" == "true" ]]; then
        if [[ -n "$message" ]]; then
            printf "\r${COLOR_GREEN}✓${COLOR_RESET} %s\n" "$message"
        else
            printf "\r${COLOR_GREEN}✓${COLOR_RESET} Done\n"
        fi
    else
        if [[ -n "$message" ]]; then
            printf "\r${COLOR_RED}✗${COLOR_RESET} %s\n" "$message"
        else
            printf "\r${COLOR_RED}✗${COLOR_RESET} Failed\n"
        fi
    fi
}

# Enhanced progress bar with percentage and ETA
function show_progress_bar() {
    local current="$1"
    local total="$2"
    local prefix="${3:-Progress}"
    local suffix="${4:-}"
    local bar_length="${5:-40}"
    
    local percentage=$((current * 100 / total))
    local filled=$((current * bar_length / total))
    local empty=$((bar_length - filled))
    
    # Create the bar
    local bar=""
    for ((i=0; i<filled; i++)); do
        bar+="█"
    done
    for ((i=0; i<empty; i++)); do
        bar+="░"
    done
    
    printf "\r${COLOR_CYAN}%s${COLOR_RESET} [%s] %3d%% (%d/%d) %s" \
        "$prefix" "$bar" "$percentage" "$current" "$total" "$suffix"
}

# Live command execution with progress feedback
function execute_with_progress() {
    local command="$1"
    local description="$2"
    local log_file="${3:-/tmp/install-progress.log}"
    local show_output="${4:-false}"
    
    PROGRESS_LOG="$log_file"
    
    # Start the spinner
    start_spinner "$description"
    
    # Execute command and capture result
    local exit_code=0
    if [[ "$show_output" == "true" ]]; then
        # Show live output
        cleanup_spinner
        echo -e "${COLOR_BLUE}[EXEC]${COLOR_RESET} $description"
        echo -e "${COLOR_DIM}Running: $command${COLOR_RESET}"
        eval "$command" 2>&1 | while IFS= read -r line; do
            echo "  $line"
        done
        exit_code=${PIPESTATUS[0]}
    else
        # Silent execution with spinner
        if ! eval "$command" >> "$log_file" 2>&1; then
            exit_code=1
        fi
        
        # Stop spinner with result
        if [[ $exit_code -eq 0 ]]; then
            stop_spinner "true" "$description completed"
        else
            stop_spinner "false" "$description failed"
        fi
    fi
    
    return $exit_code
}

# Install package with live progress
function install_with_progress() {
    local package="$1"
    local package_manager="$2"
    local description="${3:-Installing $package}"
    local log_file="${4:-/tmp/install-progress.log}"
    local show_output="${5:-false}"
    
    local install_cmd=""
    case "$package_manager" in
        apt)
            install_cmd="sudo apt install -y $package"
            ;;
        dnf)
            install_cmd="sudo dnf install -y $package"
            ;;
        pacman)
            install_cmd="sudo pacman -S --noconfirm $package"
            ;;
        brew)
            install_cmd="brew install $package"
            ;;
        npm)
            install_cmd="npm install -g $package"
            ;;
        pip|pip3)
            install_cmd="pip3 install $package"
            ;;
        *)
            echo -e "${COLOR_RED}[ERROR]${COLOR_RESET} Unknown package manager: $package_manager"
            return 1
            ;;
    esac
    
    execute_with_progress "$install_cmd" "$description" "$log_file" "$show_output"
}

# Download with progress
function download_with_progress() {
    local url="$1"
    local destination="$2"
    local description="${3:-Downloading $(basename "$url")}"
    
    if command -v curl >/dev/null 2>&1; then
        start_spinner "$description"
        if curl -fsSL -o "$destination" "$url" 2>/dev/null; then
            stop_spinner "true" "Downloaded $(basename "$destination")"
            return 0
        else
            stop_spinner "false" "Failed to download $(basename "$destination")"
            return 1
        fi
    elif command -v wget >/dev/null 2>&1; then
        start_spinner "$description"
        if wget -q -O "$destination" "$url" 2>/dev/null; then
            stop_spinner "true" "Downloaded $(basename "$destination")"
            return 0
        else
            stop_spinner "false" "Failed to download $(basename "$destination")"
            return 1
        fi
    else
        echo -e "${COLOR_RED}[ERROR]${COLOR_RESET} Neither curl nor wget available"
        return 1
    fi
}

# Multi-step progress tracker
function init_multi_step() {
    local total_steps="$1"
    local title="${2:-Installation Progress}"
    
    echo -e "\n${COLOR_BOLD}${COLOR_CYAN}$title${COLOR_RESET}"
    echo -e "${COLOR_DIM}Total steps: $total_steps${COLOR_RESET}\n"
    
    export MULTI_STEP_CURRENT=0
    export MULTI_STEP_TOTAL="$total_steps"
}

function step_progress() {
    local step_name="$1"
    local step_number="${2:-}"
    
    if [[ -z "$step_number" ]]; then
        MULTI_STEP_CURRENT=$((MULTI_STEP_CURRENT + 1))
        step_number=$MULTI_STEP_CURRENT
    else
        MULTI_STEP_CURRENT="$step_number"
    fi
    
    echo -e "${COLOR_BLUE}[STEP $step_number/$MULTI_STEP_TOTAL]${COLOR_RESET} $step_name"
}

function complete_multi_step() {
    local success="${1:-true}"
    local message="${2:-Installation completed}"
    
    echo ""
    if [[ "$success" == "true" ]]; then
        echo -e "${COLOR_GREEN}✓ $message${COLOR_RESET}"
    else
        echo -e "${COLOR_RED}✗ $message${COLOR_RESET}"
    fi
    echo ""
}

# Real-time log following
function follow_log() {
    local log_file="$1"
    local search_pattern="${2:-.*}"
    local timeout="${3:-30}"
    
    if [[ ! -f "$log_file" ]]; then
        echo -e "${COLOR_YELLOW}[WARN]${COLOR_RESET} Log file not found: $log_file"
        return 1
    fi
    
    echo -e "${COLOR_DIM}Following log: $log_file${COLOR_RESET}"
    timeout "$timeout" tail -f "$log_file" | grep --line-buffered "$search_pattern" || true
}

# Package installation status checker
function check_installation_status() {
    local package_name="$1"
    local package_manager="$2"
    
    case "$package_manager" in
        apt)
            dpkg -l | grep -q "^ii.*$package_name" 2>/dev/null
            ;;
        dnf)
            dnf list installed | grep -q "$package_name" 2>/dev/null
            ;;
        pacman)
            pacman -Qi "$package_name" >/dev/null 2>&1
            ;;
        brew)
            brew list | grep -q "$package_name" 2>/dev/null
            ;;
        npm)
            npm list -g --depth=0 | grep -q "$package_name" 2>/dev/null
            ;;
        pip|pip3)
            pip3 list | grep -q "$package_name" 2>/dev/null
            ;;
        *)
            command -v "$package_name" >/dev/null 2>&1
            ;;
    esac
}

# Batch installation with progress
function batch_install_with_progress() {
    local package_manager="$1"
    shift
    local packages=("$@")
    
    local total=${#packages[@]}
    init_multi_step "$total" "Installing ${total} packages"
    
    local success_count=0
    local failed_packages=()
    
    for i in "${!packages[@]}"; do
        local package="${packages[$i]}"
        step_progress "Installing $package" $((i + 1))
        
        if install_with_progress "$package" "$package_manager" "Installing $package" "/tmp/batch-install-$package.log"; then
            success_count=$((success_count + 1))
        else
            failed_packages+=("$package")
        fi
    done
    
    # Summary
    echo ""
    echo -e "${COLOR_BOLD}Installation Summary:${COLOR_RESET}"
    echo -e "${COLOR_GREEN}✓ Successful: $success_count/$total${COLOR_RESET}"
    
    if [[ ${#failed_packages[@]} -gt 0 ]]; then
        echo -e "${COLOR_RED}✗ Failed: ${#failed_packages[@]}${COLOR_RESET}"
        for pkg in "${failed_packages[@]}"; do
            echo -e "  ${COLOR_RED}• $pkg${COLOR_RESET}"
        done
        complete_multi_step "false" "Installation completed with errors"
        return 1
    else
        complete_multi_step "true" "All packages installed successfully!"
        return 0
    fi
}

# Export functions for use in other scripts
export -f show_spinner start_spinner stop_spinner show_progress_bar
export -f execute_with_progress install_with_progress download_with_progress
export -f init_multi_step step_progress complete_multi_step follow_log
export -f check_installation_status batch_install_with_progress cleanup_spinner