#!/usr/bin/env bash

# Comprehensive Dependency Installer for Dotfiles Architecture
# Supports interactive mode and --all flag for automated installation

set -uo pipefail  # Removed -e to prevent script exit on errors

# Configuration
# Global tracking for installation results
declare -a INSTALLATION_SUCCESS=()
declare -a INSTALLATION_FAILED=()
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_DIR="${DOTFILES_LOG_DIR:-$HOME/.config/dotfiles/.logs}"
LOG_FILE="$LOG_DIR/install-dependencies.log"
INSTALL_ALL=false

# Load utilities if available
if [[ -f "$SCRIPT_DIR/../core/utils.sh" ]]; then
    source "$SCRIPT_DIR/../core/utils.sh"
else
    # Fallback functions with professional styling
    log_info() { echo -e "\033[34m[INFO]\033[0m $*" | tee -a "$LOG_FILE"; }
    log_warn() { echo -e "\033[33m[WARN]\033[0m $*" | tee -a "$LOG_FILE"; }
    log_error() { echo -e "\033[31m[ERROR]\033[0m $*" | tee -a "$LOG_FILE"; }
    log_success() { echo -e "\033[32m[SUCCESS]\033[0m $*" | tee -a "$LOG_FILE"; }
    log_step() { echo -e "\033[36m[STEP]\033[0m $*" | tee -a "$LOG_FILE"; }
fi

# Load enhanced progress utilities
if [[ -f "$SCRIPT_DIR/../core/progress-utils.sh" ]]; then
    source "$SCRIPT_DIR/../core/progress-utils.sh"
    PROGRESS_UTILS_AVAILABLE=true
else
    PROGRESS_UTILS_AVAILABLE=false
    log_warn "Enhanced progress utilities not available, using basic progress indicators"
fi

# Progress indicator for installations (basic fallback)
show_install_progress() {
    local section_name="$1"
    local current="$2"
    local total="$3"
    local item="$4"
    
    local width=40
    local percentage=$((current * 100 / total))
    local completed=$((current * width / total))
    local remaining=$((width - completed))
    
    printf "\r\033[36m[$section_name]\033[0m "
    printf "[%${completed}s%${remaining}s] %d/%d %s" | tr ' ' '█' | sed "s/█\{$remaining\}$/$(printf "%${remaining}s" | tr ' ' '░')/" 
    printf " Installing: %s..." "$item"
}

# Create log directory
mkdir -p "$LOG_DIR"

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

# Package Manager Detection
detect_package_manager() {
    if command -v apt &> /dev/null; then
        export PKG_MANAGER="apt"
        export PKG_INSTALL="sudo apt install -y"
        export PKG_UPDATE="sudo apt update"
    elif command -v dnf &> /dev/null; then
        export PKG_MANAGER="dnf"
        export PKG_INSTALL="sudo dnf install -y"
        export PKG_UPDATE="sudo dnf update"
    elif command -v pacman &> /dev/null; then
        export PKG_MANAGER="pacman"
        export PKG_INSTALL="sudo pacman -S --noconfirm"
        export PKG_UPDATE="sudo pacman -Sy"
    elif command -v brew &> /dev/null; then
        export PKG_MANAGER="brew"
        export PKG_INSTALL="brew install"
        export PKG_UPDATE="brew update"
    else
        log_error "No supported package manager found! Continuing with limited functionality..."
        export PKG_MANAGER="none"
        export PKG_INSTALL="echo 'No package manager available for'"
        export PKG_UPDATE="echo 'No package manager available for update'"
    fi
    
    log_info "Using package manager: $PKG_MANAGER"
}

# Interactive prompt function
ask_install() {
    local section_name="$1"
    
    if [[ "$INSTALL_ALL" == true ]]; then
        return 0
    fi
    
    echo ""
    read -p "📦 Install $section_name? (y/n): " -n 1 -r
    echo ""
    
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        return 0
    else
        log_info "Skipping $section_name"
        return 1
    fi
}

# Check if command exists
command_exists() {
    command -v "$1" &> /dev/null
}

# Install if not exists
install_if_missing() {
    local cmd="$1"
    local package="${2:-$1}"
    
    if command_exists "$cmd"; then
        log_success "✓ $cmd is already installed"
        INSTALLATION_SUCCESS+=("$cmd")
        return 0
    fi
    
    log_info "Installing $package..."
    if [[ "$PROGRESS_UTILS_AVAILABLE" == true ]]; then
        if install_with_progress "$package" "$PKG_MANAGER" "Installing $package" "$LOG_FILE"; then
            log_success "✓ Successfully installed $package"
            INSTALLATION_SUCCESS+=("$cmd")
            return 0
        else
            log_error "✗ Failed to install $package"
            INSTALLATION_FAILED+=("$cmd")
            return 1
        fi
    else
        if $PKG_INSTALL "$package" >> "$LOG_FILE" 2>&1; then
            log_success "✓ Successfully installed $package"
            INSTALLATION_SUCCESS+=("$cmd")
            return 0
        else
            log_error "✗ Failed to install $package"
            INSTALLATION_FAILED+=("$cmd")
            return 1
        fi
    fi
}

# Install CLI tool with custom installation method
install_cli_tool() {
    local cmd="$1"
    local name="$2"
    local install_func="$3"
    
    if command_exists "$cmd"; then
        log_success "✓ $name is already installed ($(command -v "$cmd"))"
        INSTALLATION_SUCCESS+=("$name")
        return 0
    fi
    
    log_info "Installing $name..."
    
    if [[ "$PROGRESS_UTILS_AVAILABLE" == true ]]; then
        start_spinner "Installing $name"
        (
            set -e
            $install_func
        ) >> "$LOG_FILE" 2>&1
        local exit_code=$?
        if [[ $exit_code -eq 0 ]] && command_exists "$cmd"; then
            stop_spinner true "$name installed"
            log_success "✓ Successfully installed $name"
            INSTALLATION_SUCCESS+=("$name")
            return 0
        else
            stop_spinner false "$name installation failed"
            log_error "✗ Failed to install $name (exit code: $exit_code)"
            log_warn "Check $LOG_FILE for details"
            INSTALLATION_FAILED+=("$name")
            return 1
        fi
    else
        (
            set -e
            $install_func
        ) >> "$LOG_FILE" 2>&1
        
        local exit_code=$?
        
        if [[ $exit_code -eq 0 ]] && command_exists "$cmd"; then
            log_success "✓ Successfully installed $name"
            INSTALLATION_SUCCESS+=("$name")
            return 0
        else
            log_error "✗ Failed to install $name (exit code: $exit_code)"
            log_warn "Check $LOG_FILE for details"
            INSTALLATION_FAILED+=("$name")
            return 1
        fi
    fi
}

# Core System Dependencies
install_core_deps() {
    if ! ask_install "Core System Dependencies"; then return 0; fi
    
    log_info "🔧 Installing core system dependencies..."
    
    local core_packages=()
    
    case "$PKG_MANAGER" in
        apt)
            core_packages=(
                "curl" "wget" "git" "jq" "sed" "grep" "awk"
                "build-essential" "software-properties-common"
                "apt-transport-https" "ca-certificates" "gnupg"
                "lsb-release" "unzip" "zip" "tree"
            )
            ;;
        dnf)
            core_packages=(
                "curl" "wget" "git" "jq" "sed" "grep" "gawk"
                "gcc" "gcc-c++" "make" "unzip" "zip" "tree"
            )
            ;;
        pacman)
            core_packages=(
                "curl" "wget" "git" "jq" "sed" "grep" "gawk"
                "base-devel" "unzip" "zip" "tree"
            )
            ;;
        brew)
            core_packages=(
                "curl" "wget" "git" "jq" "gnu-sed" "grep" "gawk"
                "unzip" "zip" "tree"
            )
            ;;
    esac
    
    if [[ "$PROGRESS_UTILS_AVAILABLE" == true ]]; then
        # Use batch installation with progress tracking
        batch_install_with_progress "$PKG_MANAGER" "${core_packages[@]}" || true
    else
        # Fallback to individual installation
        for package in "${core_packages[@]}"; do
            install_if_missing "${package%% *}" "$package" || true  # Continue on failure
        done
    fi
}

# Modern CLI Tools
install_modern_cli() {
    if ! ask_install "Modern CLI Tools (ripgrep, fzf, bat, eza, etc.)"; then return 0; fi
    
    log_info "🚀 Installing modern CLI tools..."
    
    # ripgrep
    if ! command_exists "rg"; then
        case "$PKG_MANAGER" in
            apt)
                install_if_missing "rg" "ripgrep" || true
                ;;
            *)
                install_if_missing "rg" "ripgrep" || true
                ;;
        esac
    fi
    
    # fzf
    if ! command_exists "fzf"; then
        install_if_missing "fzf" "fzf" || true
    fi
    
    # bat (better cat)
    if ! command_exists "bat" && ! command_exists "batcat"; then
        case "$PKG_MANAGER" in
            apt)
                install_if_missing "batcat" "bat"
                # Create symlink for consistency
                if command_exists "batcat" && ! command_exists "bat"; then
                    sudo ln -sf "$(which batcat)" /usr/local/bin/bat 2>/dev/null || true
                fi
                ;;
            *)
                install_if_missing "bat" "bat"
                ;;
        esac
    fi
    
    # eza (modern ls)
    if ! command_exists "eza"; then
        case "$PKG_MANAGER" in
            apt)
                # Add eza repository for latest version
                log_info "Adding eza repository..."
                wget -qO- https://raw.githubusercontent.com/eza-community/eza/main/deb.asc | sudo gpg --dearmor -o /etc/apt/keyrings/gierens.gpg
                echo "deb [signed-by=/etc/apt/keyrings/gierens.gpg] http://deb.gierens.de stable main" | sudo tee /etc/apt/sources.list.d/gierens.list
                sudo chmod 644 /etc/apt/keyrings/gierens.gpg /etc/apt/sources.list.d/gierens.list
                $PKG_UPDATE >> "$LOG_FILE" 2>&1
                install_if_missing "eza" "eza"
                ;;
            brew)
                install_if_missing "eza" "eza"
                ;;
            *)
                log_warn "eza installation not automated for $PKG_MANAGER, install manually"
                ;;
        esac
    fi
    
    # fd (better find)
    if ! command_exists "fd"; then
        case "$PKG_MANAGER" in
            apt)
                install_if_missing "fd" "fd-find"
                # Create symlink for consistency
                if command_exists "fdfind" && ! command_exists "fd"; then
                    sudo ln -sf "$(which fdfind)" /usr/local/bin/fd 2>/dev/null || true
                fi
                ;;
            *)
                install_if_missing "fd" "fd"
                ;;
        esac
    fi
    
    # zoxide (better cd)
    if ! command_exists "zoxide"; then
        case "$PKG_MANAGER" in
            apt|dnf|pacman)
                # Install from GitHub releases for latest version
                log_info "Installing zoxide from GitHub releases..."
                local zoxide_version
                zoxide_version=$(curl -s https://api.github.com/repos/ajeetdsouza/zoxide/releases/latest | jq -r .tag_name)
                local zoxide_url="https://github.com/ajeetdsouza/zoxide/releases/download/${zoxide_version}/zoxide-${zoxide_version#v}-x86_64-unknown-linux-musl.tar.gz"
                
                wget -O /tmp/zoxide.tar.gz "$zoxide_url" >> "$LOG_FILE" 2>&1
                tar -xzf /tmp/zoxide.tar.gz -C /tmp >> "$LOG_FILE" 2>&1
                sudo mv /tmp/zoxide /usr/local/bin/zoxide
                sudo chmod +x /usr/local/bin/zoxide
                rm -f /tmp/zoxide.tar.gz
                log_success "✓ Installed zoxide ${zoxide_version}"
                ;;
            brew)
                install_if_missing "zoxide" "zoxide"
                ;;
        esac
    fi
}

# Development Tools
install_dev_tools() {
    if ! ask_install "Development Tools (Node.js, Python, Docker, etc.)"; then return 0; fi
    
    log_info "💻 Installing development tools..."
    
    # Node.js and npm
    if ! command_exists "node"; then
        case "$PKG_MANAGER" in
            apt)
                # Install NodeSource repository for latest LTS
                log_info "Installing Node.js LTS..."
                curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash - >> "$LOG_FILE" 2>&1
                install_if_missing "node" "nodejs"
                ;;
            *)
                install_if_missing "node" "nodejs"
                ;;
        esac
    fi
    
    # Install npm if not available
    if command_exists "node" && ! command_exists "npm"; then
        install_if_missing "npm" "npm"
    fi
    
    # Python 3 and pip
    if ! command_exists "python3"; then
        install_if_missing "python3" "python3"
    fi
    
    if ! command_exists "pip3"; then
        case "$PKG_MANAGER" in
            apt)
                install_if_missing "pip3" "python3-pip"
                ;;
            *)
                install_if_missing "pip3" "python3-pip"
                ;;
        esac
    fi
    
    # Docker
    if ! command_exists "docker"; then
        case "$PKG_MANAGER" in
            apt)
                log_info "Installing Docker from official repository..."
                curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg >> "$LOG_FILE" 2>&1
                echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
                $PKG_UPDATE >> "$LOG_FILE" 2>&1
                install_if_missing "docker" "docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin"
                
                # Add user to docker group
                sudo usermod -aG docker "$USER"
                log_warn "You need to log out and back in for Docker group membership to take effect"
                ;;
            *)
                install_if_missing "docker" "docker"
                ;;
        esac
    fi
}

# Shell and Terminal Tools
install_shell_tools() {
    if ! ask_install "Shell & Terminal Tools (zsh, starship, tmux, etc.)"; then return 0; fi
    
    log_info "🐚 Installing shell and terminal tools..."
    
    # Zsh
    if ! command_exists "zsh"; then
        install_if_missing "zsh" "zsh"
    fi
    
    # Starship prompt
    if ! command_exists "starship"; then
        log_info "Installing Starship prompt..."
        curl -sS https://starship.rs/install.sh | sh -s -- --yes >> "$LOG_FILE" 2>&1
        log_success "✓ Installed Starship prompt"
    fi
    
    # tmux
    if ! command_exists "tmux"; then
        install_if_missing "tmux" "tmux"
    fi
    
    # GNU stow for dotfile management
    if ! command_exists "stow"; then
        install_if_missing "stow" "stow"
    fi
}

# TypeScript and JavaScript Tools
install_js_ts_tools() {
    if ! ask_install "JavaScript/TypeScript Tools (tsx, bun, etc.)"; then return 0; fi
    
    log_info "📜 Installing JavaScript/TypeScript tools..."
    
    # Ensure npm is available
    if ! command_exists "npm"; then
        log_error "npm is required for JS/TS tools. Install Node.js first."
        return 1
    fi
    
    # tsx for TypeScript execution
    if ! command_exists "tsx"; then
        log_info "Installing tsx globally..."
        sudo npm install -g tsx >> "$LOG_FILE" 2>&1
        log_success "✓ Installed tsx"
    fi
    
    # Bun (fast JavaScript runtime)
    if ! command_exists "bun"; then
        log_info "Installing Bun runtime..."
        curl -fsSL https://bun.sh/install | bash >> "$LOG_FILE" 2>&1
        # Add bun to PATH for current session
        export PATH="$HOME/.bun/bin:$PATH"
        log_success "✓ Installed Bun runtime"
        log_warn "Add ~/.bun/bin to your PATH in shell configuration"
    fi
}

# Testing and Quality Tools
install_testing_tools() {
    if ! ask_install "Testing & Quality Tools (shellcheck, bats, etc.)"; then return 0; fi
    
    log_info "🧪 Installing testing and quality tools..."
    
    # ShellCheck
    if ! command_exists "shellcheck"; then
        case "$PKG_MANAGER" in
            apt)
                install_if_missing "shellcheck" "shellcheck"
                ;;
            *)
                install_if_missing "shellcheck" "shellcheck"
                ;;
        esac
    fi
    
    # BATS (Bash Automated Testing System)
    if ! command_exists "bats"; then
        case "$PKG_MANAGER" in
            apt)
                # Install from GitHub for latest version
                log_info "Installing BATS from GitHub..."
                git clone https://github.com/bats-core/bats-core.git /tmp/bats >> "$LOG_FILE" 2>&1
                cd /tmp/bats
                sudo ./install.sh /usr/local >> "$LOG_FILE" 2>&1
                cd "$SCRIPT_DIR"
                rm -rf /tmp/bats
                log_success "✓ Installed BATS"
                ;;
            brew)
                install_if_missing "bats" "bats-core"
                ;;
            *)
                log_warn "BATS installation not automated for $PKG_MANAGER"
                ;;
        esac
    fi
}

# CLI Development Tools
install_cli_tools() {
    if ! ask_install "CLI Development Tools (gh, vercel, neon, turso, gemini)"; then return 0; fi
    
    log_info "📟 Installing CLI development tools..."
    
    # GitHub CLI - continue on failure
    install_cli_tool "gh" "GitHub CLI" install_github_cli || true
    
    # Vercel CLI - continue on failure
    install_cli_tool "vercel" "Vercel CLI" install_vercel_cli || true
    
    # Neon CLI - continue on failure
    install_cli_tool "neonctl" "Neon CLI" install_neon_cli || true
    
    # Turso CLI - continue on failure
    install_cli_tool "turso" "Turso CLI" install_turso_cli || true
    
    # Gemini CLI - continue on failure
    install_cli_tool "gemini" "Gemini CLI" install_gemini_cli || true
    
    log_info "✓ Finished CLI tools installation (check summary for results)"
}

# GitHub CLI installation
install_github_cli() {
    if [[ "$PKG_MANAGER" == "apt" ]]; then
        # Add GitHub CLI repository
        if ! curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg 2>/dev/null; then
            echo "Failed to download GitHub CLI keyring" >&2
            return 1
        fi
        sudo chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg || true
        echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null || true
        $PKG_UPDATE || {
            echo "Failed to update package list" >&2
            return 1
        }
        $PKG_INSTALL gh || {
            echo "Failed to install GitHub CLI via apt" >&2
            return 1
        }
    else
        # Fallback to binary installation for non-apt systems
        local gh_version
        gh_version=$(curl -s https://api.github.com/repos/cli/cli/releases/latest | jq -r .tag_name 2>/dev/null || echo "v2.40.1")
        local gh_url="https://github.com/cli/cli/releases/download/${gh_version}/gh_${gh_version#v}_linux_amd64.tar.gz"
        
        if [[ "$PROGRESS_UTILS_AVAILABLE" == true ]]; then
            if ! download_with_progress "$gh_url" "/tmp/gh.tar.gz" "Downloading GitHub CLI ${gh_version}"; then
                echo "Failed to download GitHub CLI from $gh_url" >&2
                return 1
            fi
        else
            if ! wget -O /tmp/gh.tar.gz "$gh_url" 2>/dev/null; then
                echo "Failed to download GitHub CLI from $gh_url" >&2
                return 1
            fi
        fi
        
        if ! tar -xzf /tmp/gh.tar.gz -C /tmp 2>/dev/null; then
            echo "Failed to extract GitHub CLI archive" >&2
            rm -f /tmp/gh.tar.gz || true
            return 1
        fi
        
        if ! sudo mv "/tmp/gh_${gh_version#v}_linux_amd64/bin/gh" /usr/local/bin/ 2>/dev/null; then
            echo "Failed to install GitHub CLI binary" >&2
            rm -rf /tmp/gh.tar.gz "/tmp/gh_${gh_version#v}_linux_amd64" || true
            return 1
        fi
        
        sudo chmod +x /usr/local/bin/gh || true
        rm -rf /tmp/gh.tar.gz "/tmp/gh_${gh_version#v}_linux_amd64" || true
    fi
}

# Vercel CLI installation
install_vercel_cli() {
    if ! command_exists "npm"; then
        echo "npm is required for Vercel CLI. Install Node.js first." >&2
        return 1
    fi
    npm install -g vercel || {
        echo "Failed to install Vercel CLI via npm" >&2
        return 1
    }
}

# Neon CLI installation
install_neon_cli() {
    # Install via official curl script (works on all Linux systems)
    if ! curl -sSL https://binaries.neon.tech/neon/install.sh | bash; then
        echo "Failed to install Neon CLI via installation script" >&2
        return 1
    fi
    # Add to PATH for current session
    export PATH="$HOME/.neon/bin:$PATH"
}

# Turso CLI installation
install_turso_cli() {
    # Install via official curl script (works on all Linux systems)
    if ! curl -sSfL https://get.turso.com/install.sh | bash; then
        echo "Failed to install Turso CLI via installation script" >&2
        return 1
    fi
    # Add to PATH for current session
    export PATH="$HOME/.turso:$PATH"
}

# Gemini CLI installation (Google AI CLI)
install_gemini_cli() {
    # Install via npm (most reliable method)
    if command_exists "npm"; then
        if ! npm install -g @google/generative-ai; then
            echo "Failed to install Gemini CLI via npm" >&2
            return 1
        fi
    else
        # Try pip as alternative for Python version
        if command_exists "pip3"; then
            if ! pip3 install google-generativeai; then
                echo "Failed to install google-generativeai via pip" >&2
                return 1
            fi
            # Create a simple wrapper script
            if ! sudo tee /usr/local/bin/gemini > /dev/null << 'EOF'
#!/usr/bin/env python3
import sys
import google.generativeai as genai
# Simple wrapper - users will need to configure API key
if __name__ == "__main__":
    print("Gemini CLI installed via Python. Configure with: export GOOGLE_API_KEY=your_key")
    print("For full CLI functionality, install via npm: npm install -g @google/generative-ai")
EOF
            then
                echo "Failed to create Gemini CLI wrapper" >&2
                return 1
            fi
            sudo chmod +x /usr/local/bin/gemini || true
        else
            echo "Neither npm nor pip3 available for Gemini CLI installation" >&2
            return 1
        fi
    fi
}

# GUI Programs Installation
install_gui_programs() {
    if ! ask_install "GUI Programs (Beekeeper Studio, Kiro, Cursor IDE)"; then return 0; fi
    
    log_info "🖥️ Installing GUI programs..."
    
    # Create programs directory
    mkdir -p "$HOME/programs"
    
    # Install Beekeeper Studio
    if ! command_exists "beekeeper-studio"; then
        log_info "Installing Beekeeper Studio..."
        
        if [[ "$PROGRESS_UTILS_AVAILABLE" == true ]]; then
            start_spinner "Setting up Beekeeper Studio repository"
            (
                curl -fsSL https://deb.beekeeperstudio.io/beekeeper.key | sudo gpg --dearmor --output /usr/share/keyrings/beekeeper.gpg
                sudo chmod go+r /usr/share/keyrings/beekeeper.gpg
                echo "deb [signed-by=/usr/share/keyrings/beekeeper.gpg] https://deb.beekeeperstudio.io stable main" | sudo tee /etc/apt/sources.list.d/beekeeper-studio-app.list > /dev/null
            ) >> "$LOG_FILE" 2>&1
            
            if [[ ${PIPESTATUS[0]} -eq 0 ]]; then
                stop_spinner true "Beekeeper Studio repository added"
                
                # Update and install
                if execute_with_progress "sudo apt update && sudo apt install beekeeper-studio -y" "Installing Beekeeper Studio" "$LOG_FILE"; then
                    INSTALLATION_SUCCESS+=("beekeeper-studio")
                else
                    INSTALLATION_FAILED+=("beekeeper-studio")
                fi
            else
                stop_spinner false "Failed to add Beekeeper Studio repository"
                INSTALLATION_FAILED+=("beekeeper-studio")
            fi
        else
            # Fallback without progress utilities
            (
                curl -fsSL https://deb.beekeeperstudio.io/beekeeper.key | sudo gpg --dearmor --output /usr/share/keyrings/beekeeper.gpg
                sudo chmod go+r /usr/share/keyrings/beekeeper.gpg
                echo "deb [signed-by=/usr/share/keyrings/beekeeper.gpg] https://deb.beekeeperstudio.io stable main" | sudo tee /etc/apt/sources.list.d/beekeeper-studio-app.list > /dev/null
                sudo apt update && sudo apt install beekeeper-studio -y
            ) >> "$LOG_FILE" 2>&1
            
            if [[ $? -eq 0 ]]; then
                log_success "✓ Successfully installed Beekeeper Studio"
                INSTALLATION_SUCCESS+=("beekeeper-studio")
            else
                log_error "✗ Failed to install Beekeeper Studio"
                INSTALLATION_FAILED+=("beekeeper-studio")
            fi
        fi
    else
        log_success "✓ Beekeeper Studio is already installed"
        INSTALLATION_SUCCESS+=("beekeeper-studio")
    fi
    
    # Install Kiro (AWS Code Editor)
    local kiro_deb="$HOME/programs/kiro.deb"
    if ! command_exists "kiro" && [[ ! -f "$HOME/programs/kiro" ]]; then
        log_info "Installing Kiro (AWS Code Editor)..."
        
        local kiro_url="https://prod.download.desktop.kiro.dev/releases/202509232137--distro-linux-x64-deb/202509232137-distro-linux-x64.deb"
        
        if [[ "$PROGRESS_UTILS_AVAILABLE" == true ]]; then
            if download_with_progress "$kiro_url" "$kiro_deb" "Downloading Kiro"; then
                if execute_with_progress "sudo dpkg -i '$kiro_deb'" "Installing Kiro package" "$LOG_FILE"; then
                    INSTALLATION_SUCCESS+=("kiro")
                else
                    log_warn "Kiro package installation failed, trying to fix dependencies..."
                    execute_with_progress "sudo apt-get install -f -y" "Fixing Kiro dependencies" "$LOG_FILE"
                    if command_exists "kiro"; then
                        INSTALLATION_SUCCESS+=("kiro")
                    else
                        INSTALLATION_FAILED+=("kiro")
                    fi
                fi
            else
                INSTALLATION_FAILED+=("kiro")
            fi
        else
            # Fallback without progress utilities
            if wget -O "$kiro_deb" "$kiro_url" >> "$LOG_FILE" 2>&1; then
                if sudo dpkg -i "$kiro_deb" >> "$LOG_FILE" 2>&1; then
                    log_success "✓ Successfully installed Kiro"
                    INSTALLATION_SUCCESS+=("kiro")
                else
                    log_warn "Kiro package installation failed, trying to fix dependencies..."
                    sudo apt-get install -f -y >> "$LOG_FILE" 2>&1
                    if command_exists "kiro"; then
                        log_success "✓ Kiro installed after dependency fix"
                        INSTALLATION_SUCCESS+=("kiro")
                    else
                        log_error "✗ Failed to install Kiro"
                        INSTALLATION_FAILED+=("kiro")
                    fi
                fi
            else
                log_error "✗ Failed to download Kiro"
                INSTALLATION_FAILED+=("kiro")
            fi
        fi
    else
        log_success "✓ Kiro is already installed"
        INSTALLATION_SUCCESS+=("kiro")
    fi
    
    # Install Cursor IDE
    local cursor_deb="$HOME/programs/cursor.deb"
    if ! command_exists "cursor" && [[ ! -f "$HOME/programs/cursor" ]]; then
        log_info "Installing Cursor IDE..."
        
        # Use the provided Cursor IDE download URL
        local cursor_url="https://downloads.cursor.com/production/b753cece5c67c47cb5637199a5a5de2b7100c18f/linux/arm64/deb/cursor_1.6.35_arm64.deb"
        
        if [[ "$PROGRESS_UTILS_AVAILABLE" == true ]]; then
            if download_with_progress "$cursor_url" "$cursor_deb" "Downloading Cursor IDE"; then
                if execute_with_progress "sudo dpkg -i '$cursor_deb'" "Installing Cursor IDE package" "$LOG_FILE"; then
                    INSTALLATION_SUCCESS+=("cursor")
                else
                    log_warn "Cursor IDE package installation failed, trying to fix dependencies..."
                    execute_with_progress "sudo apt-get install -f -y" "Fixing Cursor IDE dependencies" "$LOG_FILE"
                    if command_exists "cursor"; then
                        INSTALLATION_SUCCESS+=("cursor")
                    else
                        INSTALLATION_FAILED+=("cursor")
                    fi
                fi
            else
                INSTALLATION_FAILED+=("cursor")
            fi
        else
            # Fallback without progress utilities
            if wget -O "$cursor_deb" "$cursor_url" >> "$LOG_FILE" 2>&1; then
                if sudo dpkg -i "$cursor_deb" >> "$LOG_FILE" 2>&1; then
                    log_success "✓ Successfully installed Cursor IDE"
                    INSTALLATION_SUCCESS+=("cursor")
                else
                    log_warn "Cursor IDE package installation failed, trying to fix dependencies..."
                    sudo apt-get install -f -y >> "$LOG_FILE" 2>&1
                    if command_exists "cursor"; then
                        log_success "✓ Cursor IDE installed after dependency fix"
                        INSTALLATION_SUCCESS+=("cursor")
                    else
                        log_error "✗ Failed to install Cursor IDE"
                        INSTALLATION_FAILED+=("cursor")
                    fi
                fi
            else
                log_error "✗ Failed to download Cursor IDE"
                INSTALLATION_FAILED+=("cursor")
            fi
        fi
    else
        log_success "✓ Cursor IDE is already installed"
        INSTALLATION_SUCCESS+=("cursor")
    fi
    
    # Cleanup downloaded .deb files
    rm -f "$kiro_deb" "$cursor_deb" 2>/dev/null || true
}

# Fonts and Appearance
install_fonts() {
    if ! ask_install "Fonts (Nerd Fonts for terminal icons)"; then return 0; fi
    
    log_info "🔤 Installing fonts..."
    
    # Create fonts directory
    local fonts_dir="$HOME/.local/share/fonts"
    mkdir -p "$fonts_dir"
    
    # Install JetBrains Mono Nerd Font
    if ! fc-list | grep -i "jetbrains.*mono.*nerd" > /dev/null; then
        log_info "Installing JetBrains Mono Nerd Font..."
        local font_version
        font_version=$(curl -s https://api.github.com/repos/ryanoasis/nerd-fonts/releases/latest | jq -r .tag_name)
        local font_url="https://github.com/ryanoasis/nerd-fonts/releases/download/${font_version}/JetBrainsMono.zip"
        
        wget -O /tmp/JetBrainsMono.zip "$font_url" >> "$LOG_FILE" 2>&1
        unzip -q /tmp/JetBrainsMono.zip -d "$fonts_dir" >> "$LOG_FILE" 2>&1
        rm -f /tmp/JetBrainsMono.zip
        
        # Refresh font cache
        fc-cache -fv >> "$LOG_FILE" 2>&1
        log_success "✓ Installed JetBrains Mono Nerd Font"
    fi
}

# Update system packages
update_system() {
    log_info "📦 Updating system packages..."
    
    if [[ "$PROGRESS_UTILS_AVAILABLE" == true ]]; then
        execute_with_progress "$PKG_UPDATE" "Updating package lists" "$LOG_FILE"
        
        local upgrade_cmd=""
        case "$PKG_MANAGER" in
            apt)
                upgrade_cmd="sudo apt upgrade -y"
                ;;
            dnf)
                upgrade_cmd="sudo dnf upgrade -y"
                ;;
            pacman)
                upgrade_cmd="sudo pacman -Su --noconfirm"
                ;;
            brew)
                upgrade_cmd="brew upgrade"
                ;;
        esac
        
        if [[ -n "$upgrade_cmd" ]]; then
            execute_with_progress "$upgrade_cmd" "Upgrading packages" "$LOG_FILE"
        fi
    else
        $PKG_UPDATE >> "$LOG_FILE" 2>&1
        
        case "$PKG_MANAGER" in
            apt)
                sudo apt upgrade -y >> "$LOG_FILE" 2>&1
                ;;
            dnf)
                sudo dnf upgrade -y >> "$LOG_FILE" 2>&1
                ;;
            pacman)
                sudo pacman -Su --noconfirm >> "$LOG_FILE" 2>&1
                ;;
            brew)
                brew upgrade >> "$LOG_FILE" 2>&1
                ;;
        esac
    fi
    
    log_success "✓ System packages updated"
}

# Show installation summary
show_summary() {
    echo ""
    echo "╭─────────────────────────────────────────────────────────────────╮"
    echo "│              $(tput bold)$(tput setaf 6)🎉 Installation Summary$(tput sgr0)                        │"
    echo "╰─────────────────────────────────────────────────────────────────╯"
    echo ""
    
    # Show successful installations
    if [[ ${#INSTALLATION_SUCCESS[@]} -gt 0 ]]; then
        log_success "✓ Successfully Installed (${#INSTALLATION_SUCCESS[@]}):"
        for tool in "${INSTALLATION_SUCCESS[@]}"; do
            echo "    ✓ $tool"
        done
        echo ""
    fi
    
    # Show failed installations
    if [[ ${#INSTALLATION_FAILED[@]} -gt 0 ]]; then
        log_error "✗ Failed to Install (${#INSTALLATION_FAILED[@]}):"
        for tool in "${INSTALLATION_FAILED[@]}"; do
            echo "    ✗ $tool"
        done
        echo ""
        log_warn "Check $LOG_FILE for detailed error information"
        echo ""
    fi
    
    # Overall status
    local total_attempted=$((${#INSTALLATION_SUCCESS[@]} + ${#INSTALLATION_FAILED[@]}))
    if [[ ${#INSTALLATION_FAILED[@]} -eq 0 ]]; then
        log_success "🎆 All tools installed successfully! ($total_attempted/$total_attempted)"
    else
        log_info "📊 Installation completed with some failures: ${#INSTALLATION_SUCCESS[@]}/$total_attempted successful"
    fi
    
    echo ""
    log_info "📝 System Information:"
    echo "  📝 Log file: $LOG_FILE"
    echo "  💻 OS: $OS_PRETTY"
    echo "  📦 Package Manager: $PKG_MANAGER"
    echo ""
    
    log_info "🚀 Next Steps:"
    echo "  1️⃣ Restart your terminal or run: $(tput setaf 3)source ~/.zshrc$(tput sgr0)"
    echo "  2️⃣ Run script architecture setup: $(tput setaf 3)./scripts/install-new-tools.sh$(tput sgr0)"
    echo "  3️⃣ Test your new tools: $(tput setaf 3)docker-manager help$(tput sgr0)"
    echo ""
    
    if command_exists "docker" && ! groups "$USER" | grep -q "docker"; then
        log_warn "⚠️  Docker requires logout/login to use without sudo"
    fi
    
    log_info "🌟 Your development environment setup is complete!"
}

# Help function
show_help() {
    echo "Comprehensive Dependency Installer"
    echo ""
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  --all, -a     Install all dependencies without prompting"
    echo "  --help, -h    Show this help message"
    echo ""
    echo "Installation Sections:"
    echo "  • Core System Dependencies"
    echo "  • Modern CLI Tools (ripgrep, fzf, bat, eza, etc.)"
    echo "  • Development Tools (Node.js, Python, Docker)"
    echo "  • Shell & Terminal Tools (zsh, starship, tmux)"
    echo "  • JavaScript/TypeScript Tools (tsx, bun)"
    echo "  • Testing & Quality Tools (shellcheck, bats)"
    echo "  • CLI Development Tools (gh, vercel, neon, turso, gemini)"
    echo "  • GUI Programs (Beekeeper Studio, Kiro, Cursor IDE)"
    echo "  • Fonts (Nerd Fonts)"
    echo ""
    echo "Examples:"
    echo "  $0                # Interactive installation"
    echo "  $0 --all          # Install everything"
}

# Main installation function
main() {
    echo ""
    echo "╭─────────────────────────────────────────────────────────────────╮"
    echo "│          $(tput bold)$(tput setaf 6)💻 Professional Dependency Installer$(tput sgr0)              │"
    echo "│              $(tput setaf 8)Modern Development Tools & Utilities$(tput sgr0)              │"
    echo "╰─────────────────────────────────────────────────────────────────╯"
    echo ""
    
    # Initialize logging
    mkdir -p "$LOG_DIR" 2>/dev/null || true
    echo "=== Dependencies Installation Started at $(date) ===" >> "$LOG_FILE"
    
    detect_os
    detect_package_manager
    
    if [[ "$INSTALL_ALL" == true ]]; then
        log_info "🚀 Installing ALL dependencies automatically..."
    else
        log_info "🤔 Interactive mode - you'll be prompted for each section"
    fi
    
    echo ""
    update_system
    echo ""
    
    install_core_deps
    echo ""
    
    install_modern_cli
    echo ""
    
    install_dev_tools
    echo ""
    
    install_shell_tools
    echo ""
    
    install_js_ts_tools
    echo ""
    
    install_testing_tools
    echo ""
    
    install_cli_tools
    echo ""
    
    install_gui_programs
    echo ""
    
    install_fonts
    
    show_summary
}

# Parse command line arguments
case "${1:-}" in
    "--all"|"-a")
        INSTALL_ALL=true
        main
        ;;
    "--help"|"-h"|"help")
        show_help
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