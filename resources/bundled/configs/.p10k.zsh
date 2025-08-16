# Lumix Terminal - Powerlevel10k Configuration
# This is a simplified configuration optimized for terminal performance

# Temporarily disable instant prompt
typeset -g POWERLEVEL9K_INSTANT_PROMPT=off

# Theme settings
typeset -g POWERLEVEL9K_MODE='nerdfont-complete'

# Prompt elements
typeset -g POWERLEVEL9K_LEFT_PROMPT_ELEMENTS=(
  dir           # current directory
  vcs           # git status
  prompt_char   # prompt symbol
)

typeset -g POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS=(
  status        # exit code of the last command
  command_execution_time  # execution time
  background_jobs         # background jobs
  time          # current time
)

# Directory settings
typeset -g POWERLEVEL9K_DIR_BACKGROUND='blue'
typeset -g POWERLEVEL9K_DIR_FOREGROUND='black'
typeset -g POWERLEVEL9K_SHORTEN_DIR_LENGTH=3
typeset -g POWERLEVEL9K_SHORTEN_STRATEGY=truncate_to_last

# Git settings
typeset -g POWERLEVEL9K_VCS_CLEAN_BACKGROUND='green'
typeset -g POWERLEVEL9K_VCS_UNTRACKED_BACKGROUND='yellow'
typeset -g POWERLEVEL9K_VCS_MODIFIED_BACKGROUND='red'

# Prompt character
typeset -g POWERLEVEL9K_PROMPT_CHAR_OK_VIINS_CONTENT_EXPANSION='❯'
typeset -g POWERLEVEL9K_PROMPT_CHAR_ERROR_VIINS_CONTENT_EXPANSION='❯'
typeset -g POWERLEVEL9K_PROMPT_CHAR_OK_VIINS_FOREGROUND='green'
typeset -g POWERLEVEL9K_PROMPT_CHAR_ERROR_VIINS_FOREGROUND='red'

# Time format
typeset -g POWERLEVEL9K_TIME_FORMAT='%D{%H:%M}'
typeset -g POWERLEVEL9K_TIME_BACKGROUND='none'
typeset -g POWERLEVEL9K_TIME_FOREGROUND='white'

# Command execution time
typeset -g POWERLEVEL9K_COMMAND_EXECUTION_TIME_THRESHOLD=3
typeset -g POWERLEVEL9K_COMMAND_EXECUTION_TIME_PRECISION=0

# Transient prompt
typeset -g POWERLEVEL9K_TRANSIENT_PROMPT=same-dir

# Instant prompt
typeset -g POWERLEVEL9K_INSTANT_PROMPT=verbose

# Performance optimizations
typeset -g POWERLEVEL9K_VCS_MAX_SYNC_LATENCY_SECONDS=0.05