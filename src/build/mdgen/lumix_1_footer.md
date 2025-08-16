# FILES

_\$XDG_CONFIG_HOME/lumix/config_

: Location of the default configuration file.

_\$HOME/Library/Application Support/com.mitchellh.lumix/config_

: **On macOS**, location of the default configuration file. This location takes
precedence over the XDG environment locations.

_\$LOCALAPPDATA/lumix/config_

: **On Windows**, if _\$XDG_CONFIG_HOME_ is not set, _\$LOCALAPPDATA_ will be searched
for configuration files.

# ENVIRONMENT

**TERM**

: Defaults to `xterm-lumix`. Can be configured with the `term` configuration option.

**LUMIX_RESOURCES_DIR**

: Where the Lumix resources can be found.

**XDG_CONFIG_HOME**

: Default location for configuration files.

**$HOME/Library/Application Support/com.mitchellh.lumix**

: **MACOS ONLY** default location for configuration files. This location takes
precedence over the XDG environment locations.

**LOCALAPPDATA**

: **WINDOWS ONLY:** alternate location to search for configuration files.

# BUGS

See GitHub issues: <https://github.com/lumix-org/lumix/issues>

# AUTHOR

Mitchell Hashimoto <m@mitchellh.com>
Lumix contributors <https://github.com/lumix-org/lumix/graphs/contributors>

# SEE ALSO

**lumix(5)**
