#!/usr/bin/env bash

# Script Architecture Consistency Linter
# Validates naming conventions and executable bits

set -euo pipefail

# Load shared helpers
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$(cd "$SCRIPT_DIR/../../" && pwd)"

if [[ -f "$DOTFILES_DIR/scripts/_shared/helpers.sh" ]]; then
    source "$DOTFILES_DIR/scripts/_shared/helpers.sh"
fi

# Configuration
SCRIPTS_DIR="$DOTFILES_DIR/scripts"
BIN_DIR="$DOTFILES_DIR/bin"

function check_naming_convention() {
    local file="$1"
    local type="$2"
    local basename_file
    
    basename_file=$(basename "$file")
    
    case "$type" in
        "script_dir")
            if [[ ! "$basename_file" =~ ^[a-z0-9-]+$ ]]; then
                log_error "Script directory name '$basename_file' violates naming convention (should be kebab-case)"
                return 1
            fi
            ;;
        "bin_file")
            if [[ ! "$basename_file" =~ ^[a-z0-9-]+$ ]]; then
                log_error "Bin file name '$basename_file' violates naming convention (should be kebab-case)"
                return 1
            fi
            ;;
        "logic_file")
            if [[ ! "$basename_file" =~ ^[a-z0-9-]+-logic$ ]]; then
                log_error "Logic file name '$basename_file' violates naming convention (should end with -logic)"
                return 1
            fi
            ;;
        "help_file")
            if [[ ! "$basename_file" =~ ^[a-z0-9-]+-help$ ]]; then
                log_error "Help file name '$basename_file' violates naming convention (should end with -help)"
                return 1
            fi
            ;;
    esac
    
    return 0
}

function check_executable_bits() {
    local file="$1"
    local description="$2"
    
    if [[ ! -x "$file" ]]; then
        log_error "$description '$file' is not executable"
        return 1
    fi
    
    return 0
}

function check_shebang() {
    local file="$1"
    local description="$2"
    
    if [[ ! -f "$file" ]]; then
        return 0
    fi
    
    local first_line
    first_line=$(head -n1 "$file")
    
    if [[ ! "$first_line" =~ ^#!/ ]]; then
        log_error "$description '$file' missing shebang line"
        return 1
    fi
    
    return 0
}

function check_script_structure() {
    local script_dir="$1"
    local script_name
    local issues=0
    
    script_name=$(basename "$script_dir")
    
    # Check directory naming
    if ! check_naming_convention "$script_dir" "script_dir"; then
        ((issues++))
    fi
    
    # Check for required files
    local logic_file="$script_dir/${script_name}-logic"
    local help_file="$script_dir/${script_name}-help"
    
    if [[ ! -f "$logic_file" ]]; then
        log_error "Missing required logic file: $logic_file"
        ((issues++))
    else
        check_naming_convention "$logic_file" "logic_file" || ((issues++))
        check_executable_bits "$logic_file" "Logic file" || ((issues++))
        check_shebang "$logic_file" "Logic file" || ((issues++))
    fi
    
    if [[ ! -f "$help_file" ]]; then
        log_warn "Missing help file: $help_file (recommended but not required)"
    else
        check_naming_convention "$help_file" "help_file" || ((issues++))
        check_executable_bits "$help_file" "Help file" || ((issues++))
        check_shebang "$help_file" "Help file" || ((issues++))
    fi
    
    # Check for config file
    local config_file="$script_dir/config.json"
    if [[ -f "$config_file" ]]; then
        if ! jq . "$config_file" &> /dev/null; then
            log_error "Config file '$config_file' contains invalid JSON"
            ((issues++))
        fi
    fi
    
    return $issues
}

function check_bin_file() {
    local bin_file="$1"
    local issues=0
    
    # Check naming
    if ! check_naming_convention "$bin_file" "bin_file"; then
        ((issues++))
    fi
    
    # Check executable bits
    if ! check_executable_bits "$bin_file" "Bin file"; then
        ((issues++))
    fi
    
    # Check shebang
    if ! check_shebang "$bin_file" "Bin file"; then
        ((issues++))
    fi
    
    # Check if it sources shared helpers
    if grep -q "scripts/_shared/helpers.sh" "$bin_file"; then
        log_success "Bin file '$bin_file' properly sources shared helpers"
    else
        log_warn "Bin file '$bin_file' does not source shared helpers"
    fi
    
    return $issues
}

function lint_all_scripts() {
    local total_issues=0
    local checked_scripts=0
    local checked_bins=0
    
    log_info "🔍 Linting script architecture..."
    echo ""
    
    # Check all script directories
    if [[ -d "$SCRIPTS_DIR" ]]; then
        for script_dir in "$SCRIPTS_DIR"/*; do
            if [[ -d "$script_dir" && "$(basename "$script_dir")" != "_shared" ]]; then
                log_info "Checking script directory: $(basename "$script_dir")"
                if ! check_script_structure "$script_dir"; then
                    ((total_issues++))
                fi
                ((checked_scripts++))
                echo ""
            fi
        done
    fi
    
    # Check all bin files
    if [[ -d "$BIN_DIR" ]]; then
        for bin_file in "$BIN_DIR"/*; do
            if [[ -f "$bin_file" ]]; then
                log_info "Checking bin file: $(basename "$bin_file")"
                if ! check_bin_file "$bin_file"; then
                    ((total_issues++))
                fi
                ((checked_bins++))
                echo ""
            fi
        done
    fi
    
    # Summary
    echo "═══════════════════════════════════════════════════════════════"
    log_info "Lint Summary:"
    echo "  Scripts checked: $checked_scripts"
    echo "  Bin files checked: $checked_bins"
    
    if [[ $total_issues -eq 0 ]]; then
        log_success "✅ No issues found! All scripts follow the architecture conventions."
    else
        log_error "❌ Found $total_issues issue(s) that need to be addressed."
        echo ""
        log_info "Fix the issues above and run the linter again."
    fi
    
    return $total_issues
}

function fix_permissions() {
    local fixed=0
    
    log_info "🔧 Fixing file permissions..."
    
    # Fix script permissions
    if [[ -d "$SCRIPTS_DIR" ]]; then
        for script_dir in "$SCRIPTS_DIR"/*; do
            if [[ -d "$script_dir" ]]; then
                for script_file in "$script_dir"/*-logic "$script_dir"/*-help; do
                    if [[ -f "$script_file" && ! -x "$script_file" ]]; then
                        chmod +x "$script_file"
                        log_success "Fixed permissions: $script_file"
                        ((fixed++))
                    fi
                done
            fi
        done
    fi
    
    # Fix bin permissions
    if [[ -d "$BIN_DIR" ]]; then
        for bin_file in "$BIN_DIR"/*; do
            if [[ -f "$bin_file" && ! -x "$bin_file" ]]; then
                chmod +x "$bin_file"
                log_success "Fixed permissions: $bin_file"
                ((fixed++))
            fi
        done
    fi
    
    if [[ $fixed -eq 0 ]]; then
        log_info "No permission issues found"
    else
        log_success "Fixed $fixed permission issue(s)"
    fi
}

function show_lint_help() {
    print_help "Script Architecture Linter" \
        "Validates script architecture conventions and fixes common issues" \
        "lint-new-scripts [OPTIONS]" \
        "--fix-perms     Fix executable permissions on script files" \
        "--help, -h      Show this help message"
}

# Main entry point
case "${1:-}" in
    "--fix-perms")
        fix_permissions
        ;;
    "--help"|"-h"|"help")
        show_lint_help
        ;;
    "")
        if ! lint_all_scripts; then
            exit 1
        fi
        ;;
    *)
        log_error "Unknown option: $1"
        echo ""
        show_lint_help
        exit 1
        ;;
esac