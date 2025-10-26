#!/bin/bash

# Exit on error, undefined variables, and pipe failures
set -euo pipefail

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Function to print colored messages
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to safely create symlink
create_symlink() {
    local source="$1"
    local target="$2"

    if [ ! -e "$source" ]; then
        print_error "Source does not exist: $source"
        return 1
    fi

    # If target exists
    if [ -e "$target" ] || [ -L "$target" ]; then
        # If it's already a symlink to the correct location, skip
        if [ -L "$target" ] && [ "$(readlink "$target")" = "$source" ]; then
            print_info "Symlink already exists: $target -> $source"
            return 0
        fi

        # Otherwise, remove it
        print_warning "Removing existing file/symlink: $target"
        rm -rf "$target"
    fi

    # Create the symlink
    ln -s "$source" "$target"
    print_success "Created symlink: $target -> $source"
}

# Check if Oh My Zsh is installed
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    print_error "Oh My Zsh is not installed at $HOME/.oh-my-zsh"
    print_info "Please install Oh My Zsh first: https://ohmyz.sh/"
    exit 1
fi

print_info "Starting dotfiles setup from: $SCRIPT_DIR"

# Initialize and update git submodules
print_info "Updating git submodules..."
if git submodule update --init --recursive; then
    print_success "Git submodules updated successfully"
else
    print_error "Failed to update git submodules"
    exit 1
fi

# Create necessary directories
print_info "Creating necessary directories..."
mkdir -p "$HOME/.oh-my-zsh/custom/plugins"
mkdir -p "$HOME/.oh-my-zsh/functions"
print_success "Directories created"

# Create symlinks for plugins
print_info "Setting up plugin symlinks..."
create_symlink "$SCRIPT_DIR/.oh-my-zsh/custom/plugins/zsh-autosuggestions" \
               "$HOME/.oh-my-zsh/custom/plugins/zsh-autosuggestions"
create_symlink "$SCRIPT_DIR/.oh-my-zsh/custom/plugins/fast-syntax-highlighting" \
               "$HOME/.oh-my-zsh/custom/plugins/fast-syntax-highlighting"
create_symlink "$SCRIPT_DIR/.oh-my-zsh/custom/plugins/zsh-256color" \
               "$HOME/.oh-my-zsh/custom/plugins/zsh-256color"

# Create symlinks for async utilities
print_info "Setting up async utilities..."
create_symlink "$SCRIPT_DIR/zsh-async/async.zsh" \
               "$HOME/.oh-my-zsh/functions/async"
create_symlink "$SCRIPT_DIR/zsh_theme_theta-async/theta-async.zsh" \
               "$HOME/.oh-my-zsh/functions/prompt_theta_setup"

# Handle .zshrc - backup if it exists and is not a symlink
print_info "Setting up .zshrc..."
if [ -f "$HOME/.zshrc" ] && [ ! -L "$HOME/.zshrc" ]; then
    backup_file="$HOME/.zshrc.backup.$(date +%Y%m%d_%H%M%S)"
    print_warning "Backing up existing .zshrc to: $backup_file"
    mv "$HOME/.zshrc" "$backup_file"
fi

create_symlink "$SCRIPT_DIR/.zshrc" "$HOME/.zshrc"

print_success "Dotfiles setup completed successfully!"
print_info "Please restart your shell or run: source ~/.zshrc"
