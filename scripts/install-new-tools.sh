#!/usr/bin/env bash

# Script Architecture Bootstrap Installer
# Verifies dependencies and sets up the script architecture

set -euo pipefail

# Centralized logging
LOG_DIR="${DOTFILES_LOG_DIR:-$HOME/.config/dotfiles/.logs}"
LOG_FILE="$LOG_DIR/install-new-tools.log"
mkdir -p "$LOG_DIR"

# Load existing utilities if available
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ -f "$SCRIPT_DIR/core/utils.sh" ]]; then
    source "$SCRIPT_DIR/core/utils.sh"
else
    # Fallback functions (write to log file too)
    log_info() { echo -e "\033[34m[INFO]\033[0m $*" | tee -a "$LOG_FILE"; }
    log_warn() { echo -e "\033[33m[WARN]\033[0m $*" | tee -a "$LOG_FILE"; }
    log_error() { echo -e "\033[31m[ERROR]\033[0m $*" | tee -a "$LOG_FILE"; }
    log_success() { echo -e "\033[32m[SUCCESS]\033[0m $*" | tee -a "$LOG_FILE"; }
fi

# Configuration
REQUIRED_COMMANDS=("docker" "jq" "sed" "chmod" "mkdir")
OPTIONAL_COMMANDS=("python3" "node" "tsx")

function check_system_requirements() {
    log_info "🔍 Checking system requirements..."
    local missing_required=()
    local missing_optional=()
    
    # Check required commands
    for cmd in "${REQUIRED_COMMANDS[@]}"; do
        if ! command -v "$cmd" &> /dev/null; then
            missing_required+=("$cmd")
        else
            log_success "✓ $cmd is available"
        fi
    done
    
    # Check optional commands
    for cmd in "${OPTIONAL_COMMANDS[@]}"; do
        if ! command -v "$cmd" &> /dev/null; then
            missing_optional+=("$cmd")
        else
            log_success "✓ $cmd is available"
        fi
    done
    
    # Report missing required dependencies
    if [[ ${#missing_required[@]} -gt 0 ]]; then
        log_error "Missing required dependencies:"
        for cmd in "${missing_required[@]}"; do
            case "$cmd" in
                "docker")
                    echo "  - docker: sudo apt install docker.io"
                    ;;
                "jq")
                    echo "  - jq: sudo apt install jq"
                    ;;
                *)
                    echo "  - $cmd: sudo apt install $cmd"
                    ;;
            esac
        done
        return 1
    fi
    
    # Report missing optional dependencies
    if [[ ${#missing_optional[@]} -gt 0 ]]; then
        log_warn "Missing optional dependencies (some script templates won't work):"
        for cmd in "${missing_optional[@]}"; do
            case "$cmd" in
                "python3")
                    echo "  - python3: sudo apt install python3"
                    ;;
                "node")
                    echo "  - node: sudo apt install nodejs"
                    ;;
                "tsx")
                    echo "  - tsx: npm install -g tsx"
                    ;;
            esac
        done
    fi
    
    return 0
}

function fix_permissions() {
    log_info "🔧 Setting up file permissions..."
    
    local files_fixed=0
    
    # Make bin files executable
    if [[ -d "$SCRIPT_DIR/bin" ]]; then
        for file in "$SCRIPT_DIR/bin"/*; do
            if [[ -f "$file" && ! -x "$file" ]]; then
                chmod +x "$file"
                log_success "Made executable: $(basename "$file")"
                ((files_fixed++))
            fi
        done
    fi
    
    # Make script logic and help files executable
    if [[ -d "$SCRIPT_DIR/scripts" ]]; then
        find "$SCRIPT_DIR/scripts" -name "*-logic" -o -name "*-help" -o -name "*.sh" | while read -r file; do
            if [[ ! -x "$file" ]]; then
                chmod +x "$file"
                log_success "Made executable: $(basename "$file")"
                ((files_fixed++))
            fi
        done
    fi
    
    if [[ $files_fixed -eq 0 ]]; then
        log_info "All files already have correct permissions"
    else
        log_success "Fixed permissions for $files_fixed files"
    fi
}

function setup_gitignore() {
    local gitignore_file="$SCRIPT_DIR/.gitignore"
    
    if [[ ! -f "$gitignore_file" ]]; then
        log_info "📝 Creating .gitignore file..."
        cat > "$gitignore_file" << 'EOF'
# Temporary files
tmp/

# Generated config files (user-specific)
**/config.json

# Logs
*.log
.logs/

# OS generated files
ehthumbs.db
Thumbs.db
EOF
        log_success "Created .gitignore file"
    else
        log_info ".gitignore already exists"
    fi
}

function verify_architecture() {
    log_info "🏗️ Verifying script architecture..."
    
    local expected_dirs=("bin" "scripts" "scripts/_shared" "scripts/docker-manager" "scripts/script-generator")
    local missing_dirs=()
    
    for dir in "${expected_dirs[@]}"; do
        if [[ ! -d "$SCRIPT_DIR/$dir" ]]; then
            missing_dirs+=("$dir")
        fi
    done
    
    if [[ ${#missing_dirs[@]} -gt 0 ]]; then
        log_error "Missing architecture directories:"
        for dir in "${missing_dirs[@]}"; do
            echo "  - $dir"
        done
        return 1
    fi
    
    log_success "Script architecture is properly set up"
    return 0
}

function run_linter() {
    local linter_script="$SCRIPT_DIR/scripts/_shared/lint-new-scripts.sh"
    
    if [[ -x "$linter_script" ]]; then
        log_info "🔍 Running architecture linter..."
        if "$linter_script"; then
            log_success "Linter passed - no issues found"
        else
            log_warn "Linter found some issues - run the linter manually to see details"
            return 1
        fi
    else
        log_warn "Linter script not found or not executable"
    fi
}

function test_basic_functionality() {
    log_info "🧪 Testing basic functionality..."
    
    # Test docker-manager help
    if [[ -x "$SCRIPT_DIR/bin/docker-manager" ]]; then
        if "$SCRIPT_DIR/bin/docker-manager" help &> /dev/null; then
            log_success "✓ docker-manager working"
        else
            log_error "✗ docker-manager not working"
            return 1
        fi
    fi
    
    # Test generate-script help
    if [[ -x "$SCRIPT_DIR/bin/generate-script" ]]; then
        if "$SCRIPT_DIR/bin/generate-script" help &> /dev/null; then
            log_success "✓ generate-script working"
        else
            log_error "✗ generate-script not working"
            return 1
        fi
    fi
    
    return 0
}

function show_next_steps() {
    echo ""
    echo "╭─────────────────────────────────────────────────────────────────╮"
    echo "│                $(tput bold)$(tput setaf 6)Script Architecture Ready!$(tput sgr0)                  │"
    echo "╰─────────────────────────────────────────────────────────────────╯"
    echo ""
    log_info "🎉 Installation completed successfully!"
    echo ""
    log_info "Available commands:"
    echo "  docker-manager      - Docker management utility"
    echo "  generate-script     - Interactive script generator"
    echo ""
    log_info "Quick start:"
    echo "  1. Try: docker-manager help"
    echo "  2. Create a new script: generate-script"
    echo "  3. Run linter: bash scripts/_shared/lint-new-scripts.sh"
    echo ""
    log_info "For more information, check the README.md file"
    echo ""
}

function main() {
    echo ""
    echo "╭─────────────────────────────────────────────────────────────────╮"
    echo "│              $(tput bold)$(tput setaf 6)Script Architecture Bootstrap$(tput sgr0)                  │"
    echo "╰─────────────────────────────────────────────────────────────────╯"
    echo ""
    
    # Run installation steps
    if ! check_system_requirements; then
        log_error "Please install missing required dependencies and run this script again"
        exit 1
    fi
    
    echo ""
    fix_permissions
    
    echo ""
    setup_gitignore
    
    echo ""
    if ! verify_architecture; then
        log_error "Script architecture verification failed"
        exit 1
    fi
    
    echo ""
    if ! test_basic_functionality; then
        log_error "Basic functionality tests failed"
        exit 1
    fi
    
    echo ""
    run_linter
    
    show_next_steps
}

# Show help
function show_help() {
    echo "Script Architecture Bootstrap Installer"
    echo ""
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  --help, -h    Show this help message"
    echo "  --check       Only check requirements without installing"
    echo ""
    echo "This script will:"
    echo "  1. Check system requirements (docker, jq, etc.)"
    echo "  2. Set up proper file permissions"
    echo "  3. Create .gitignore file"
    echo "  4. Verify script architecture"
    echo "  5. Test basic functionality"
    echo "  6. Run architecture linter"
}

# Parse command line arguments
case "${1:-}" in
    "--help"|"-h"|"help")
        show_help
        ;;
    "--check")
        check_system_requirements
        ;;
    "")
        main
        ;;
    *)
        log_error "Unknown option: $1"
        echo ""
        show_help
        exit 1
        ;;
esac