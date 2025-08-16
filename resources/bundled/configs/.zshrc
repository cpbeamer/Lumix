# Lumix Terminal - Default ZSH Configuration
# This configuration includes Powerlevel10k theme and useful plugins

# Enable Powerlevel10k instant prompt
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Path to Lumix bundled resources
LUMIX_RESOURCES="${LUMIX_RESOURCES_DIR:-$HOME/.lumix/resources}"

# Source Powerlevel10k theme
source "$LUMIX_RESOURCES/themes/powerlevel10k/powerlevel10k.zsh-theme"

# Source plugins
source "$LUMIX_RESOURCES/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh"
source "$LUMIX_RESOURCES/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

# Basic ZSH configuration
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt SHARE_HISTORY
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_FIND_NO_DUPS

# Enable completion
autoload -Uz compinit && compinit

# Key bindings
bindkey -e  # Emacs key bindings
bindkey '^[[A' history-search-backward
bindkey '^[[B' history-search-forward

# Aliases
# Modern ls replacement with eza (if available)
# eza provides better file listings with icons, colors, and git integration
if command -v eza &> /dev/null; then
    alias ls='eza --icons --group-directories-first'
    alias ll='eza -la --icons --group-directories-first'
    alias la='eza -a --icons --group-directories-first'
    alias l='eza -F --icons --group-directories-first'
    alias lt='eza --tree --icons --group-directories-first'
    alias tree='eza --tree --icons --group-directories-first'
    alias lta='eza --tree --all --icons --group-directories-first' # tree with hidden files
else
    # Fallback to standard ls if eza is not installed
    alias ll='ls -la'
    alias la='ls -A'
    alias l='ls -CF'
fi

# Initialize zoxide (smarter cd) if available
# zoxide learns your most used directories and lets you jump to them quickly
# Usage: z <partial-name> to jump, zi for interactive selection
if command -v zoxide &> /dev/null; then
    eval "$(zoxide init zsh)"
    # Additional aliases for zoxide
    alias cd='z'  # Replace cd with zoxide for smarter navigation
    alias cdi='zi' # Interactive directory selection
    # Note: zoxide also supports 'z -' to go back, just like 'cd -'
fi

# Load user's custom configuration if it exists
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh