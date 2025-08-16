#!/bin/bash
# Install eza (modern ls replacement) for Lumix Terminal

set -e

echo "📦 Installing eza (modern ls replacement)..."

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
    *)
        echo "⚠️  Unsupported architecture: $ARCH"
        echo "   Please install eza manually: https://github.com/eza-community/eza"
        exit 1
        ;;
esac

# Function to install eza based on the platform
install_eza() {
    # Check if eza is already installed
    if command -v eza &> /dev/null; then
        echo "✅ eza is already installed"
        return 0
    fi

    case "$OS" in
        darwin)
            # macOS
            if command -v brew &> /dev/null; then
                echo "Installing eza via Homebrew..."
                brew install eza
            else
                echo "Installing eza from GitHub releases..."
                install_from_github
            fi
            ;;
        linux)
            # Linux
            if command -v apt-get &> /dev/null; then
                # Debian/Ubuntu
                echo "Installing eza for Debian/Ubuntu..."
                sudo apt-get update
                sudo apt-get install -y gpg
                sudo mkdir -p /etc/apt/keyrings
                wget -qO- https://raw.githubusercontent.com/eza-community/eza/main/deb.asc | sudo gpg --dearmor -o /etc/apt/keyrings/gierens.gpg
                echo "deb [signed-by=/etc/apt/keyrings/gierens.gpg] http://deb.gierens.de stable main" | sudo tee /etc/apt/sources.list.d/gierens.list
                sudo chmod 644 /etc/apt/keyrings/gierens.gpg /etc/apt/sources.list.d/gierens.list
                sudo apt-get update
                sudo apt-get install -y eza
            elif command -v dnf &> /dev/null; then
                # Fedora
                echo "Installing eza for Fedora..."
                sudo dnf install -y eza
            elif command -v pacman &> /dev/null; then
                # Arch Linux
                echo "Installing eza for Arch Linux..."
                sudo pacman -S --noconfirm eza
            else
                echo "Installing eza from GitHub releases..."
                install_from_github
            fi
            ;;
        *)
            echo "⚠️  Unsupported OS: $OS"
            echo "   Please install eza manually: https://github.com/eza-community/eza"
            exit 1
            ;;
    esac
}

# Function to install from GitHub releases
install_from_github() {
    echo "Downloading eza from GitHub releases..."
    
    # Create temporary directory
    TMP_DIR=$(mktemp -d)
    cd "$TMP_DIR"
    
    # Get latest release URL
    if [ "$OS" = "darwin" ]; then
        FILE_SUFFIX="macos"
    else
        FILE_SUFFIX="linux"
    fi
    
    DOWNLOAD_URL="https://github.com/eza-community/eza/releases/latest/download/eza_${ARCH}_${FILE_SUFFIX}.tar.gz"
    
    # Download and extract
    curl -L "$DOWNLOAD_URL" -o eza.tar.gz
    tar xzf eza.tar.gz
    
    # Install to user's local bin
    mkdir -p "$HOME/.local/bin"
    mv eza "$HOME/.local/bin/"
    chmod +x "$HOME/.local/bin/eza"
    
    # Add to PATH if not already there
    if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
        echo "export PATH=\"\$HOME/.local/bin:\$PATH\"" >> "$HOME/.zshrc.local"
        echo "Added ~/.local/bin to PATH in ~/.zshrc.local"
    fi
    
    # Clean up
    cd -
    rm -rf "$TMP_DIR"
    
    echo "✅ eza installed to ~/.local/bin/"
}

# Run installation
install_eza

echo ""
echo "✨ eza installation complete!"
echo "   • ls is now aliased to 'eza --icons'"
echo "   • Use 'lt' for tree view"
echo "   • Run 'eza --help' for more options"