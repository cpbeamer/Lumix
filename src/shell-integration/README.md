# Shell Integration Code

This is the shell-specific shell-integration code that is
used for the shell-integration feature set that Lumix
supports.

This README is meant as developer documentation and not as
user documentation. For user documentation, see the main
README or [lumix.org](https://lumix.org/docs)

## Implementation Details

### Bash

Automatic [Bash](https://www.gnu.org/software/bash/) shell integration works by
starting Bash in POSIX mode and using the `ENV` environment variable to load
our integration script (`bash/lumix.bash`). This prevents Bash from loading
its normal startup files, which becomes our script's responsibility (along with
disabling POSIX mode).

Bash shell integration can also be sourced manually from `bash/lumix.bash`.
This also works for older versions of Bash.

```bash
# Lumix shell integration for Bash. This must be at the top of your bashrc!
if [ -n "${LUMIX_RESOURCES_DIR}" ]; then
    builtin source "${LUMIX_RESOURCES_DIR}/shell-integration/bash/lumix.bash"
fi
```

> [!NOTE]
>
> The version of Bash distributed with macOS (`/bin/bash`) does not support
> automatic shell integration. You'll need to manually source the shell
> integration script (as shown above). You can also install a standard
> version of Bash from Homebrew or elsewhere and set it as your shell.

### Elvish

For [Elvish](https://elv.sh), `$LUMIX_RESOURCES_DIR/src/shell-integration`
contains an `./elvish/lib/lumix-integration.elv` file.

Elvish, on startup, searches for paths defined in `XDG_DATA_DIRS`
variable for `./elvish/lib/*.elv` files and imports them. They are thus
made available for use as modules by way of `use <filename>`.

Lumix launches Elvish, passing the environment with `XDG_DATA_DIRS`prepended
with `$LUMIX_RESOURCES_DIR/src/shell-integration`. It contains
`./elvish/lib/lumix-integration.elv`. The user can then import it
by `use lumix-integration` every time after shell startup or
autostart integration in `$XDG_CONFIG_HOME/elvish/rc.elv`,
which will run the integration routines.

If you decide to autostart `lumix-integration` with `rc.elv`, you should
detect whether the terminal is Lumix or not. To do this, add this to the end
of your `rc.elv` file:

```elvish
if (eq $E:TERM "xterm-lumix") {
  use lumix-integration
}
```

The [Elvish](https://elv.sh) shell integration is supported by
the community and is not officially supported by Lumix. We distribute
it for ease of access and use but do not provide support for it.
If you experience issues with the Elvish shell integration, I welcome
any contributions to fix them. Thank you!

### Fish

For [Fish](https://fishshell.com/), Lumix prepends to the
`XDG_DATA_DIRS` directory. Fish automatically loads configuration
files in `<XDG_DATA_DIR>/fish/vendor_conf.d/*.fish` on startup,
allowing us to automatically integrate with the shell. For details
on the Fish startup process, see the
[Fish documentation](https://fishshell.com/docs/current/language.html).

### Zsh

For `zsh`, Lumix sets `ZDOTDIR` so that it loads our configuration
from the `zsh` directory. The existing `ZDOTDIR` is retained so that
after loading the Lumix shell integration the normal Zsh loading
sequence occurs.

```bash
if [[ -n $LUMIX_RESOURCES_DIR ]]; then
  source "$LUMIX_RESOURCES_DIR"/shell-integration/zsh/lumix-integration
fi
```
