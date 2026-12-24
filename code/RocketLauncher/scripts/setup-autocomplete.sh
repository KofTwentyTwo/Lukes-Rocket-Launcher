#!/bin/bash

# 🚀 Zsh Autocomplete Setup for Luke's Rocket Launcher
# This script helps you set up autocomplete for the build.sh script

set -e

# Colors for pretty output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# ----------- Pretty printers -----------
print_status()  { echo -e "${GREEN}🔧 $1${NC}"; }
print_warning() { echo -e "${YELLOW}⚠️  $1${NC}"; }
print_error()   { echo -e "${RED}❌ $1${NC}"; }
print_info()    { echo -e "${BLUE}ℹ️  $1${NC}"; }
print_success() { echo -e "${GREEN}✅ $1${NC}"; }

# ----------- Helper Functions -----------
show_manual_config() {
    local completion_dir="$1"
    local zshrc="$2"
    
    print_info "Please manually add these lines to your $zshrc file:"
    echo ""
    echo "  # Luke's Rocket Launcher autocomplete"
    echo "  fpath=($completion_dir \$fpath)"
    echo "  autoload -U compinit && compinit"
    echo ""
    print_info "Or run the script with appropriate permissions:"
    echo "  sudo ./scripts/setup-autocomplete.sh install"
}

# ----------- Help -----------
show_help() {
    echo -e "${GREEN}🚀 Zsh Autocomplete Setup for Luke's Rocket Launcher${NC}"
    echo ""
    echo -e "${BLUE}Usage:${NC}"
    echo "  ./scripts/setup-autocomplete.sh [option]"
    echo ""
    echo -e "${BLUE}Options:${NC}"
    echo "  install     # Install autocomplete (default)"
    echo "  uninstall   # Remove autocomplete"
    echo "  status      # Check autocomplete status"
    echo "  help        # Show this help"
    echo ""
    echo -e "${BLUE}What this does:${NC}"
    echo "  • Installs zsh completion for ./scripts/build.sh"
    echo "  • Enables tab completion for all build commands"
    echo "  • Works with: build.sh, ./scripts/build.sh, ./build.sh"
    echo ""
    echo -e "${BLUE}After installation:${NC}"
    echo "  • Tab complete commands: ./scripts/build.sh <TAB>"
    echo "  • Tab complete board selection: ./scripts/build.sh board <TAB>"
    echo "  • Tab complete presets: ./scripts/build.sh --preset <TAB>"
}

# ----------- Detect shell -----------
detect_shell() {
    local current_shell=$(basename "$SHELL")
    echo "$current_shell"
}

# ----------- Find zsh completion directory -----------
find_completion_dir() {
    local completion_dir=""
    
    # Common locations
    local possible_dirs=(
        "$HOME/.zsh/completions"
        "$HOME/.oh-my-zsh/completions"
        "$HOME/.zshrc.d/completions"
        "/usr/local/share/zsh/site-functions"
        "/usr/share/zsh/site-functions"
        "$HOME/.local/share/zsh/site-functions"
    )
    
    for dir in "${possible_dirs[@]}"; do
        if [[ -d "$dir" ]]; then
            completion_dir="$dir"
            break
        fi
    done
    
    echo "$completion_dir"
}

# ----------- Install autocomplete -----------
install_autocomplete() {
    local shell=$(detect_shell)
    
    if [[ "$shell" != "zsh" ]]; then
        print_error "This script only works with zsh. Current shell: $shell"
        print_info "Please run: chsh -s /bin/zsh"
        exit 1
    fi
    
    print_status "Installing zsh autocomplete for build.sh..."
    
    # Find completion directory
    local completion_dir=$(find_completion_dir)
    
    if [[ -z "$completion_dir" ]]; then
        # Create a local completion directory
        completion_dir="$HOME/.zsh/completions"
        print_info "Creating completion directory: $completion_dir"
        mkdir -p "$completion_dir"
    fi
    
    # Copy completion script
    local completion_file="$completion_dir/_build.sh"
    local source_file="scripts/_build.sh"
    
    if [[ ! -f "$source_file" ]]; then
        print_error "Completion script not found: $source_file"
        exit 1
    fi
    
    cp "$source_file" "$completion_file"
    print_success "Completion script installed to: $completion_file"
    
    # Check if completion directory is in fpath
    local zshrc="$HOME/.zshrc"
    if [[ -f "$zshrc" ]]; then
        if grep -q "fpath.*$completion_dir" "$zshrc" 2>/dev/null; then
            print_info "Completion directory already in fpath"
        else
            print_info "Adding completion directory to fpath in $zshrc"
            
            # Check if file is writable
            if [[ -w "$zshrc" ]]; then
                if echo "" >> "$zshrc" 2>/dev/null && \
                   echo "# Luke's Rocket Launcher autocomplete" >> "$zshrc" 2>/dev/null && \
                   echo "fpath=($completion_dir \$fpath)" >> "$zshrc" 2>/dev/null && \
                   echo "autoload -U compinit && compinit" >> "$zshrc" 2>/dev/null; then
                    print_success "Configuration added to $zshrc"
                else
                    print_warning "Failed to write to $zshrc"
                    show_manual_config "$completion_dir" "$zshrc"
                fi
            else
                print_warning "File $zshrc is not writable (permission denied)"
                show_manual_config "$completion_dir" "$zshrc"
            fi
        fi
    else
        print_warning "No .zshrc found. Please manually add to your zsh configuration:"
        echo "  fpath=($completion_dir \$fpath)"
        echo "  autoload -U compinit && compinit"
    fi
    
    print_success "Autocomplete installation complete!"
    echo ""
    print_info "To activate autocomplete:"
    echo "  1. Restart your terminal, OR"
    echo "  2. Run: source $zshrc"
    echo ""
    print_info "Then try: ./scripts/build.sh <TAB>"
}

# ----------- Uninstall autocomplete -----------
uninstall_autocomplete() {
    print_status "Uninstalling zsh autocomplete for build.sh..."
    
    # Find completion directory
    local completion_dir=$(find_completion_dir)
    
    if [[ -z "$completion_dir" ]]; then
        print_warning "No completion directory found"
        return 0
    fi
    
    # Remove completion script
    local completion_file="$completion_dir/_build.sh"
    if [[ -f "$completion_file" ]]; then
        rm "$completion_file"
        print_success "Removed: $completion_file"
    else
        print_info "Completion script not found: $completion_file"
    fi
    
    # Remove from .zshrc if present
    local zshrc="$HOME/.zshrc"
    if [[ -f "$zshrc" ]]; then
        if grep -q "Luke's Rocket Launcher autocomplete" "$zshrc" 2>/dev/null; then
            print_info "Removing autocomplete configuration from $zshrc"
            # Remove the lines we added
            sed -i.bak '/# Luke'\''s Rocket Launcher autocomplete/,+3d' "$zshrc"
            print_success "Configuration removed from $zshrc"
        else
            print_info "No autocomplete configuration found in $zshrc"
        fi
    fi
    
    print_success "Autocomplete uninstallation complete!"
}

# ----------- Check status -----------
check_status() {
    print_status "Checking autocomplete status..."
    
    local shell=$(detect_shell)
    print_info "Current shell: $shell"
    
    if [[ "$shell" != "zsh" ]]; then
        print_warning "Not using zsh - autocomplete won't work"
        return 1
    fi
    
    # Find completion directory
    local completion_dir=$(find_completion_dir)
    
    if [[ -z "$completion_dir" ]]; then
        print_error "No completion directory found"
        return 1
    fi
    
    print_info "Completion directory: $completion_dir"
    
    # Check completion script
    local completion_file="$completion_dir/_build.sh"
    if [[ -f "$completion_file" ]]; then
        print_success "Completion script: ✅ Found"
    else
        print_error "Completion script: ❌ Missing"
        return 1
    fi
    
    # Check fpath configuration
    local zshrc="$HOME/.zshrc"
    if [[ -f "$zshrc" ]]; then
        if grep -q "fpath.*$completion_dir" "$zshrc" 2>/dev/null; then
            print_success "fpath configuration: ✅ Found"
        else
            print_warning "fpath configuration: ⚠️  Missing"
            print_info "Add to $zshrc: fpath=($completion_dir \$fpath)"
        fi
    else
        print_warning "No .zshrc found"
    fi
    
    print_success "Autocomplete status check complete!"
}

# ----------- Main -----------
main() {
    local command=${1:-"install"}
    
    case $command in
        "help"|"-h"|"--help")
            show_help
            ;;
        "install")
            install_autocomplete
            ;;
        "uninstall")
            uninstall_autocomplete
            ;;
        "status")
            check_status
            ;;
        *)
            print_error "Unknown command: $command"
            show_help
            exit 1
            ;;
    esac
}

# ----------- Run main -----------
main "$@"
