#!/bin/bash
# Install zoxide (smarter cd) for Lumix Terminal

set -e

echo "📦 Installing zoxide (smarter cd command)..."

# Detect OS and architecture
OS=$(uname -s | tr '[:upper:]' '[:lower:]')
ARCH=$(uname -m)

# Convert architecture names
case "$ARCH" in
    x86_64)
        ARCH="x86_64"
        ;;
    aarch64|arm64)
        ARCH="aarch64"
        ;;
    armv7l)
        ARCH="armv7"
        ;;
    *)
        echo "⚠️  Unsupported architecture: $ARCH"
        echo "   Please install zoxide manually: https://github.com/ajeetdsouza/zoxide"
        exit 1
        ;;
esac

# Function to install zoxide based on the platform
install_zoxide() {
    # Check if zoxide is already installed
    if command -v zoxide &> /dev/null; then
        echo "✅ zoxide is already installed"
        return 0
    fi

    case "$OS" in
        darwin)
            # macOS
            if command -v brew &> /dev/null; then
                echo "Installing zoxide via Homebrew..."
                brew install zoxide
            else
                echo "Installing zoxide from GitHub releases..."
                install_from_github
            fi
            ;;
        linux)
            # Linux
            if command -v apt-get &> /dev/null; then
                # Debian/Ubuntu
                echo "Installing zoxide from GitHub releases..."
                install_from_github
            elif command -v dnf &> /dev/null; then
                # Fedora
                echo "Installing zoxide for Fedora..."
                sudo dnf install -y zoxide
            elif command -v pacman &> /dev/null; then
                # Arch Linux
                echo "Installing zoxide for Arch Linux..."
                sudo pacman -S --noconfirm zoxide
            elif command -v apk &> /dev/null; then
                # Alpine Linux
                echo "Installing zoxide for Alpine Linux..."
                sudo apk add zoxide
            else
                echo "Installing zoxide from GitHub releases..."
                install_from_github
            fi
            ;;
        *)
            echo "⚠️  Unsupported OS: $OS"
            echo "   Please install zoxide manually: https://github.com/ajeetdsouza/zoxide"
            exit 1
            ;;
    esac
}

# Function to install from GitHub releases
install_from_github() {
    echo "Downloading zoxide from GitHub releases..."
    
    # Create temporary directory
    TMP_DIR=$(mktemp -d)
    cd "$TMP_DIR"
    
    # Determine the correct file suffix
    case "$OS" in
        darwin)
            FILE_SUFFIX="apple-darwin"
            ;;
        linux)
            FILE_SUFFIX="unknown-linux-musl"
            ;;
    esac
    
    # Get latest release
    LATEST_VERSION=$(curl -s https://api.github.com/repos/ajeetdsouza/zoxide/releases/latest | grep '"tag_name":' | sed -E 's/.*"v([^"]+)".*/\1/')
    DOWNLOAD_URL="https://github.com/ajeetdsouza/zoxide/releases/download/v${LATEST_VERSION}/zoxide-${LATEST_VERSION}-${ARCH}-${FILE_SUFFIX}.tar.gz"
    
    echo "Downloading from: $DOWNLOAD_URL"
    
    # Download and extract
    curl -L "$DOWNLOAD_URL" -o zoxide.tar.gz
    tar xzf zoxide.tar.gz
    
    # Install to user's local bin
    mkdir -p "$HOME/.local/bin"
    mv zoxide "$HOME/.local/bin/"
    chmod +x "$HOME/.local/bin/zoxide"
    
    # Add to PATH if not already there
    if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
        echo "export PATH=\"\$HOME/.local/bin:\$PATH\"" >> "$HOME/.zshrc.local"
        echo "Added ~/.local/bin to PATH in ~/.zshrc.local"
    fi
    
    # Clean up
    cd -
    rm -rf "$TMP_DIR"
    
    echo "✅ zoxide installed to ~/.local/bin/"
}

# Run installation
install_zoxide

# Initialize zoxide database if not exists
if command -v zoxide &> /dev/null; then
    echo "Initializing zoxide database..."
    zoxide init zsh > /dev/null
fi

echo ""
echo "✨ zoxide installation complete!"
echo "   • Use 'z' to jump to frequently used directories"
echo "   • Example: 'z proj' jumps to ~/projects"
echo "   • Use 'zi' for interactive selection"
echo "   • zoxide learns from your cd usage automatically"