#!/bin/bash
# Script to download and bundle Powerlevel10k and zsh plugins

set -e

BUNDLED_DIR="$(dirname "$0")"
cd "$BUNDLED_DIR"

echo "Downloading Powerlevel10k..."
if [ -d "themes/powerlevel10k/.git" ]; then
    cd themes/powerlevel10k
    git pull
    cd ../..
else
    rm -rf themes/powerlevel10k
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git themes/powerlevel10k
fi

echo "Downloading zsh-autosuggestions..."
if [ -d "plugins/zsh-autosuggestions/.git" ]; then
    cd plugins/zsh-autosuggestions
    git pull
    cd ../..
else
    rm -rf plugins/zsh-autosuggestions
    git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions.git plugins/zsh-autosuggestions
fi

echo "Downloading zsh-syntax-highlighting..."
if [ -d "plugins/zsh-syntax-highlighting/.git" ]; then
    cd plugins/zsh-syntax-highlighting
    git pull
    cd ../..
else
    rm -rf plugins/zsh-syntax-highlighting
    git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting.git plugins/zsh-syntax-highlighting
fi

echo "Cleaning up git directories to reduce bundle size..."
find . -name ".git" -type d -exec rm -rf {} + 2>/dev/null || true

echo "Resources downloaded successfully!"