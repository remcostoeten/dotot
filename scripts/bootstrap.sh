#!/usr/bin/env bash

# Dotfiles Bootstrap Script
# One-command setup for complete development environment
# Works on Pop!_OS, Ubuntu, and other Debian-based systems

set -euo pipefail

# Configuration
DOTFILES_REPO="${DOTFILES_REPO:-https://github.com/remcostoeten/dotfiles.git}"
DOTFILES_DIR="${DOTFILES_DIR:-$HOME/.config/dot_files}"
LOG_DIR="${DOTFILES_LOG_DIR:-$HOME/.config/dotfiles/.logs}"
LOG_FILE="$LOG_DIR/bootstrap.log"
DRY_RUN=false
FORCE=false

# Create log directory
mkdir -p "$LOG_DIR"

# Professional logging and progress functions
log_info() { echo -e "\033[34m[INFO]\033[0m $*" | tee -a "$LOG_FILE"; }
log_warn() { echo -e "\033[33m[WARN]\033[0m $*" | tee -a "$LOG_FILE"; }
log_error() { echo -e "\033[31m[ERROR]\033[0m $*" | tee -a "$LOG_FILE"; }
log_success() { echo -e "\033[32m[SUCCESS]\033[0m $*" | tee -a "$LOG_FILE"; }
log_step() { echo -e "\033[36m[STEP]\033[0m $*" | tee -a "$LOG_FILE"; }

# Progress spinner function
show_spinner() {
    local pid=$1
    local delay=0.1
    local spinstr='|/-\\'
    local temp
    echo -n "$2 "
    while [ "$(ps a | awk '{print $1}' | grep $pid)" ]; do
        temp=${spinstr#?}
        printf " [%c]  " "$spinstr"
        local spinstr=$temp${spinstr%"$temp"}
        sleep $delay
        printf "\b\b\b\b\b\b"
    done
    printf "    \b\b\b\b"
    echo -e "\033[32m✓\033[0m"
}

# Progress bar function
show_progress() {
    local current=$1
    local total=$2
    local width=30
    local percentage=$((current * 100 / total))
    local completed=$((current * width / total))
    local remaining=$((width - completed))
    
    printf "\r\033[36m[%3d%%]\033[0m [" "$percentage"
    if [[ $completed -gt 0 ]]; then
        printf "%.${completed}s" "$(printf '%*s' "$completed" '' | tr ' ' '█')"
    fi
    if [[ $remaining -gt 0 ]]; then
        printf "%.${remaining}s" "$(printf '%*s' "$remaining" '' | tr ' ' '░')"
    fi
    printf "] (%d/%d)" "$current" "$total"
}

# OS Detection
detect_os() {
    if [[ -f /etc/os-release ]]; then
        source /etc/os-release
        export OS_ID="$ID"
        export OS_VERSION="$VERSION_ID"
        export OS_PRETTY="$PRETTY_NAME"
    else
        export OS_ID="unknown"
        export OS_VERSION="unknown"
        export OS_PRETTY="Unknown OS"
    fi
    
    log_info "Detected OS: $OS_PRETTY"
}

# Check if we're running in a supported environment
check_prerequisites() {
    log_info "🔍 Checking prerequisites..."
    
    # Check if we have basic tools
    local missing_tools=()
    
    for tool in "curl" "git"; do
        if ! command -v "$tool" &> /dev/null; then
            missing_tools+=("$tool")
        fi
    done
    
    if [[ ${#missing_tools[@]} -gt 0 ]]; then
        log_error "Missing required tools: ${missing_tools[*]}"
        log_info "Installing basic prerequisites..."
        
        # Try to install missing tools
        if command -v apt &> /dev/null; then
            sudo apt update >> "$LOG_FILE" 2>&1
            sudo apt install -y "${missing_tools[@]}" >> "$LOG_FILE" 2>&1
        else
            log_error "Please install: ${missing_tools[*]}"
            exit 1
        fi
    fi
    
    log_success "✓ Prerequisites satisfied"
}

# Create development directories
create_dev_directories() {
    log_step "📁 Creating development workspace directories..."
    
    local dev_dirs=("$HOME/tmp" "$HOME/sandbox" "$HOME/dev")
    local created_count=0
    local total=${#dev_dirs[@]}
    
    echo ""
    log_info "Setting up development workspace structure:"
    echo "  📂 ~/tmp     - Temporary files and experiments"
    echo "  📂 ~/sandbox - Testing and playground projects  "
    echo "  📂 ~/dev     - Main development projects"
    echo ""
    
    for i in "${!dev_dirs[@]}"; do
        local dir="${dev_dirs[$i]}"
        local dir_name=$(basename "$dir")
        
        if [[ "$DRY_RUN" == true ]]; then
            log_info "[DRY RUN] Would create directory: $dir"
            ((created_count++))
            show_progress $((i + 1)) $total
            sleep 0.1  # Simulate work in dry run
        else
            if [[ ! -d "$dir" ]]; then
                mkdir -p "$dir" >> "$LOG_FILE" 2>&1
                log_success "✓ Created $dir"
                ((created_count++))
            else
                log_info "→ Directory $dir already exists"
            fi
            show_progress $((i + 1)) $total
        fi
    done
    
    echo ""  # New line after progress bar
    
    if [[ $created_count -eq 0 ]]; then
        log_info "All development directories already exist"
    else
        log_success "✓ Created $created_count new development directories"
    fi
    
    # Create symbolic links for easy access
    if [[ "$DRY_RUN" == false ]]; then
        log_info "Setting up convenient shortcuts..."
        
        # Create a projects symlink in dotfiles for easy reference
        if [[ ! -L "$DOTFILES_DIR/projects" ]]; then
            ln -sf "$HOME/dev" "$DOTFILES_DIR/projects" 2>/dev/null || true
            log_success "✓ Created projects shortcut: $DOTFILES_DIR/projects -> ~/dev"
        fi
    fi
}

# Clone or update dotfiles repository
setup_dotfiles_repo() {
    log_info "📦 Setting up dotfiles repository..."
    
    if [[ -d "$DOTFILES_DIR" ]]; then
        if [[ "$FORCE" == true ]]; then
            log_warn "Removing existing dotfiles directory..."
            rm -rf "$DOTFILES_DIR"
        else
            log_info "Dotfiles directory exists, updating..."
            cd "$DOTFILES_DIR"
            
            if [[ "$DRY_RUN" == true ]]; then
                log_info "[DRY RUN] Would update git repository"
                return 0
            fi
            
            git fetch origin >> "$LOG_FILE" 2>&1
            git reset --hard origin/main >> "$LOG_FILE" 2>&1
            log_success "✓ Updated dotfiles repository"
            return 0
        fi
    fi
    
    if [[ "$DRY_RUN" == true ]]; then
        log_info "[DRY RUN] Would clone $DOTFILES_REPO to $DOTFILES_DIR"
        return 0
    fi
    
    # Clone the repository
    log_info "Cloning dotfiles repository..."
    git clone "$DOTFILES_REPO" "$DOTFILES_DIR" >> "$LOG_FILE" 2>&1
    cd "$DOTFILES_DIR"
    log_success "✓ Cloned dotfiles repository"
}

# Install dependencies
install_dependencies() {
    log_info "📋 Installing dependencies..."
    
    cd "$DOTFILES_DIR"
    
    if [[ ! -x "./scripts/install-dependencies.sh" ]]; then
        log_error "scripts/install-dependencies.sh not found or not executable"
        return 1
    fi
    
    if [[ "$DRY_RUN" == true ]]; then
        log_info "[DRY RUN] Would run dependency installation"
        return 0
    fi
    
    log_info "Installing all dependencies..."
    ./scripts/install-dependencies.sh --all >> "$LOG_FILE" 2>&1
    
    log_success "✓ Dependencies installed"
}

# Setup script architecture
setup_script_architecture() {
    log_info "🏗️ Setting up script architecture..."
    
    cd "$DOTFILES_DIR"
    
    if [[ ! -x "./scripts/install-new-tools.sh" ]]; then
        log_error "scripts/install-new-tools.sh not found or not executable"
        return 1
    fi
    
    if [[ "$DRY_RUN" == true ]]; then
        log_info "[DRY RUN] Would run script architecture setup"
        return 0
    fi
    
    ./scripts/install-new-tools.sh >> "$LOG_FILE" 2>&1
    log_success "✓ Script architecture configured"
}

# Setup shell integration
setup_shell_integration() {
    log_info "🐚 Setting up Zsh integration..."
    
    # We focus on Zsh since that's what you're using
    setup_zsh_integration
}

# Setup Zsh integration
setup_zsh_integration() {
    log_info "Configuring Zsh integration..."
    
    local zshrc_file="$HOME/.zshrc"
    local dotfiles_config="
# ========================================
# Dotfiles Configuration
# ========================================
export DOTFILES=\"$DOTFILES_DIR\"
export PATH=\"\$DOTFILES/bin:\$PATH\"

# Load dotfiles alias system and core utilities
if [[ -f \"\$DOTFILES/core/init.sh\" ]]; then
    source \"\$DOTFILES/core/init.sh\"
fi

# Load dotfiles zsh configuration
if [[ -f \"\$DOTFILES/.zshrc\" ]]; then
    source \"\$DOTFILES/.zshrc\"
fi"
    
    if [[ "$DRY_RUN" == true ]]; then
        log_info "[DRY RUN] Would add dotfiles configuration to $zshrc_file"
        return 0
    fi
    
    # Create .zshrc if it doesn't exist
    if [[ ! -f "$zshrc_file" ]]; then
        touch "$zshrc_file"
        log_info "Created new .zshrc file"
    else
        # Backup existing .zshrc
        cp "$zshrc_file" "$zshrc_file.backup.$(date +%Y%m%d_%H%M%S)"
        log_info "Backed up existing .zshrc"
    fi
    
    # Check if dotfiles config is already present
    if grep -q "# Dotfiles Configuration" "$zshrc_file" 2>/dev/null; then
        log_info "Dotfiles configuration already present in .zshrc"
    else
        echo "$dotfiles_config" >> "$zshrc_file"
        log_success "✓ Added dotfiles configuration to .zshrc"
    fi
    
    # Verify the integration will work
    log_info "Verifying Zsh integration..."
    if [[ -f "$DOTFILES_DIR/core/init.sh" ]]; then
        log_success "✓ Core init system found"
    else
        log_warn "Core init system not found - aliases may not work"
    fi
}


# Verify installation
verify_installation() {
    log_info "🧪 Verifying installation..."
    
    # Test environment variables
    export DOTFILES="$DOTFILES_DIR"
    export PATH="$DOTFILES/bin:$PATH"
    
    # Test core tools
    local tools_to_test=("docker-manager" "generate-script")
    local failed_tests=()
    
    for tool in "${tools_to_test[@]}"; do
        if command -v "$tool" &> /dev/null; then
            if "$tool" help &> /dev/null; then
                log_success "✓ $tool working"
            else
                failed_tests+=("$tool")
                log_error "✗ $tool found but not functional"
            fi
        else
            failed_tests+=("$tool")
            log_error "✗ $tool not found in PATH"
        fi
    done
    
    if [[ ${#failed_tests[@]} -gt 0 ]]; then
        log_warn "Some tools failed verification: ${failed_tests[*]}"
        return 1
    fi
    
    log_success "✓ All tools verified successfully"
}

# Show completion message
show_completion() {
    echo ""
    echo "╭─────────────────────────────────────────────────────────────────╮"
    echo "│                $(tput bold)$(tput setaf 6)Bootstrap Complete!$(tput sgr0)                           │"
    echo "╰─────────────────────────────────────────────────────────────────╯"
    echo ""
    
    log_info "🎉 Dotfiles bootstrap completed successfully!"
    echo ""
    echo "📁 Dotfiles Location: $DOTFILES_DIR"
    echo "📝 Log File: $LOG_FILE"
    echo ""
    
    log_info "🚀 Available Commands:"
    echo "  docker-manager      - Docker management utility"
    echo "  generate-script     - Interactive script generator"
    echo ""
    
    log_info "🔄 To activate in current session:"
    echo "  export DOTFILES=\"$DOTFILES_DIR\""
    echo "  export PATH=\"\$DOTFILES/bin:\$PATH\""
    echo "  source \"\$DOTFILES/core/init.sh\""
    echo ""
    
    log_info "🔄 Or restart your terminal to automatically load the new configuration"
    echo ""
    
    if [[ "$DRY_RUN" == false ]]; then
        log_warn "⚠️  Some changes require a shell restart to take effect"
    fi
}

# Help function
show_help() {
    echo "Dotfiles Bootstrap Script"
    echo ""
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  --dry-run         Show what would be done without making changes"
    echo "  --force           Remove existing dotfiles directory and start fresh"
    echo "  --repo URL        Use custom repository URL"
    echo "  --dir PATH        Use custom installation directory"
    echo "  --help, -h        Show this help message"
    echo ""
    echo "Environment Variables:"
    echo "  DOTFILES_REPO     Repository URL (default: current repo)"
    echo "  DOTFILES_DIR      Installation directory (default: ~/.config/dot_files)"
    echo ""
    echo "Examples:"
    echo "  $0                            # Full installation"
    echo "  $0 --dry-run                  # Preview actions"
    echo "  $0 --force                    # Clean installation"
    echo ""
}

# Main bootstrap function
main() {
    # Professional header
    echo ""
    echo "╭─────────────────────────────────────────────────────────────────╮"
    echo "│            $(tput bold)$(tput setaf 6)🚀 Professional Dotfiles Bootstrap$(tput sgr0)             │"
    echo "│                 $(tput setaf 8)Development Environment Setup$(tput sgr0)                │"
    echo "╰─────────────────────────────────────────────────────────────────╯"
    echo ""
    
    if [[ "$DRY_RUN" == true ]]; then
        log_warn "🔍 DRY RUN MODE - No changes will be made"
        echo ""
    fi
    
    # Initialize logging
    mkdir -p "$LOG_DIR" 2>/dev/null || true
    echo "=== Bootstrap Started at $(date) ===" >> "$LOG_FILE"
    
    # Step 1: Environment Detection
    log_step "🔍 Step 1/7: Environment Detection"
    detect_os
    echo ""
    
    # Step 2: Prerequisites
    log_step "🔧 Step 2/7: Prerequisites Check"
    check_prerequisites
    echo ""
    
    # Step 3: Development Directories
    log_step "📁 Step 3/7: Development Workspace"
    create_dev_directories
    echo ""
    
    # Step 4: Repository Setup
    log_step "📦 Step 4/7: Repository Setup"
    setup_dotfiles_repo
    echo ""
    
    # Step 5: Dependencies
    log_step "💻 Step 5/7: Dependencies Installation"
    install_dependencies
    echo ""
    
    # Step 6: Script Architecture
    log_step "🏠 Step 6/7: Script Architecture"
    setup_script_architecture
    echo ""
    
    # Step 7: Shell Integration
    log_step "🐚 Step 7/7: Shell Integration"
    setup_shell_integration
    echo ""
    
    # Verification
    if [[ "$DRY_RUN" == false ]]; then
        log_step "🧪 Final Step: Verification"
        verify_installation
        echo ""
    fi
    
    show_completion
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --dry-run)
            DRY_RUN=true
            shift
            ;;
        --force)
            FORCE=true
            shift
            ;;
        --repo)
            DOTFILES_REPO="$2"
            shift 2
            ;;
        --dir)
            DOTFILES_DIR="$2"
            shift 2
            ;;
        --help|-h|help)
            show_help
            exit 0
            ;;
        *)
            log_error "Unknown option: $1"
            echo ""
            show_help
            exit 1
            ;;
    esac
done

# Run main function
main