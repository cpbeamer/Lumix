#!/bin/bash
# Lumix Terminal - First Run Shell Setup Script

set -e

LUMIX_HOME="$HOME/.lumix"
LUMIX_RESOURCES="$LUMIX_HOME/resources"
BUNDLED_DIR="$(dirname "$0")"

echo "🚀 Welcome to Lumix Terminal!"
echo "Setting up enhanced shell experience..."

# Create Lumix directories
mkdir -p "$LUMIX_RESOURCES"/{themes,plugins}

# Check if user already has configurations
if [[ -f "$HOME/.zshrc" ]]; then
    echo "📝 Existing .zshrc found. Backing up to .zshrc.pre-lumix"
    cp "$HOME/.zshrc" "$HOME/.zshrc.pre-lumix"
fi

if [[ -f "$HOME/.p10k.zsh" ]]; then
    echo "📝 Existing .p10k.zsh found. Backing up to .p10k.zsh.pre-lumix"
    cp "$HOME/.p10k.zsh" "$HOME/.p10k.zsh.pre-lumix"
fi

# Copy bundled resources
echo "📦 Installing Powerlevel10k theme..."
cp -r "$BUNDLED_DIR/themes/powerlevel10k" "$LUMIX_RESOURCES/themes/"

echo "📦 Installing zsh plugins..."
cp -r "$BUNDLED_DIR/plugins/zsh-autosuggestions" "$LUMIX_RESOURCES/plugins/"
cp -r "$BUNDLED_DIR/plugins/zsh-syntax-highlighting" "$LUMIX_RESOURCES/plugins/"

# Install configurations
echo "⚙️  Installing configuration files..."
cp "$BUNDLED_DIR/configs/.zshrc" "$HOME/.zshrc"
cp "$BUNDLED_DIR/configs/.p10k.zsh" "$HOME/.p10k.zsh"

# Install eza (modern ls replacement)
if [[ -f "$BUNDLED_DIR/install-eza.sh" ]]; then
    "$BUNDLED_DIR/install-eza.sh" || echo "⚠️  eza installation failed, but setup will continue"
fi

# Install zoxide (smarter cd)
if [[ -f "$BUNDLED_DIR/install-zoxide.sh" ]]; then
    "$BUNDLED_DIR/install-zoxide.sh" || echo "⚠️  zoxide installation failed, but setup will continue"
fi

# Create a marker file to indicate setup is complete
touch "$LUMIX_HOME/.setup-complete"

echo "✅ Lumix shell setup complete!"
echo ""
echo "🎨 Your terminal now includes:"
echo "   • Powerlevel10k theme with a clean, informative prompt"
echo "   • Zsh autosuggestions for command completion"
echo "   • Syntax highlighting for better readability"
echo "   • eza - modern ls with icons and tree view"
echo "   • zoxide - smarter cd that learns your habits"
echo ""
echo "💡 Tips:"
echo "   • Run 'p10k configure' to customize your prompt"
echo "   • Add custom configurations to ~/.zshrc.local"
echo "   • Your original configs are backed up with .pre-lumix extension"
echo ""
echo "🚀 Restart your shell or run 'exec zsh' to see the changes!"