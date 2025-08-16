# Lumix Terminal - Bundled Shell Setup

This directory contains pre-bundled shell enhancements that are automatically installed on first run of Lumix Terminal.

## What's Included

### Themes
- **Powerlevel10k** - A fast, flexible, and feature-rich ZSH theme with:
  - Git status indicators
  - Command execution time
  - Current directory with smart truncation
  - Exit status indicators
  - Background job notifications

### Plugins
- **zsh-autosuggestions** - Fish-like autosuggestions for ZSH
- **zsh-syntax-highlighting** - Syntax highlighting for the command line

### Modern Tools
- **eza** - Modern replacement for `ls` with:
  - File icons and colors
  - Git integration
  - Tree view (`lt` command)
  - Better defaults
- **zoxide** - Smarter `cd` command that:
  - Learns from your navigation habits
  - Jump to directories with partial names (`z proj` → `~/projects`)
  - Interactive selection with `zi`
  - Replaces cd seamlessly

## Configuration

### Disable Automatic Setup
To disable automatic setup, add this to your Lumix configuration:
```
lumix-bundled-setup = false
```

### Manual Setup
If you skipped automatic setup, you can run it manually:
```bash
~/.lumix/resources/bundled/setup-lumix-shell.sh
```

### Customization
- Run `p10k configure` to customize your Powerlevel10k prompt
- Add custom configurations to `~/.zshrc.local`
- Original configurations are backed up with `.pre-lumix` extension
- Use `z <partial-name>` to jump to frequently used directories
- Use `zi` for interactive directory selection with zoxide

## Directory Structure
```
bundled/
├── themes/
│   └── powerlevel10k/     # Powerlevel10k theme files
├── plugins/
│   ├── zsh-autosuggestions/
│   └── zsh-syntax-highlighting/
├── configs/
│   ├── .zshrc             # Default ZSH configuration
│   └── .p10k.zsh          # Powerlevel10k configuration
├── setup-lumix-shell.sh   # Setup script
├── install-eza.sh         # Eza installation script
└── install-zoxide.sh      # Zoxide installation script
```

## Building/Updating Resources
To update the bundled resources, run:
```bash
./download-resources.sh
```

This will download the latest versions of all themes and plugins.