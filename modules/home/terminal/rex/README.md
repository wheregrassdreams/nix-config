# terminal.rex

Declarative half of the [Rex](https://www.superlogical.com/rex) terminal
multiplexer (Superlogical, closed beta).

## What is managed

- `init.lua`: the keybindings file. Rex reads it and never writes it.

  By default it is installed at `~/.config/rex/init.lua` as a read-only store
  symlink, which is the path Rex uses on macOS and Linux. Set
  `my.terminal.rex.configPath` to install a regular file elsewhere, such as
  `%APPDATA%\rex\init.lua` for the Windows app.

- Optional activation hooks, only when `my.terminal.rex.cli.command` is found
  on `PATH`:
  - `rex config reload --autostart=false` lets a running server pick up a
    changed `init.lua` without starting one.
  - `rex skill setup` keeps the Claude/Codex/OpenCode skill and hook entries
    current. It is opt-in because it writes into the home directory of the
    environment that owns the CLI.

## What is not managed

The GUI app and its CLI. Rex is a closed beta that is not available from a
public download, and on macOS the CLI ships inside the app bundle. There is no
Homebrew cask and no nixpkgs package, so this module does not install or probe
the app.

If you have a CLI and want it on `PATH`, provide it explicitly:

```nix
my.terminal.rex.cli.package = pkgs.writeShellScriptBin "rex" ''
  exec /Applications/Rex.app/Contents/Helpers/Rex\ Server.rex/Contents/MacOS/rex "$@"
'';
```

For the Windows app from WSL, use the installed CLI instead of a package:

```nix
my.terminal.rex = {
  enable = true;
  configPath = "/mnt/c/Users/<windows-user>/AppData/Roaming/rex/init.lua";
  cli.command = "rex.exe";
  # The Windows CLI installs skills into the Windows home, not WSL's.
  # Leave cli.skillSetup at its default (false) unless that is what you want.
};
```

If the agents run in the same environment as the CLI, opt in:

```nix
my.terminal.rex.cli.skillSetup = true;
```

## Checks

```sh
rex config check
rex keymap
```

On Windows, use `rex.exe -- config check` or `rex.exe -- keymap`. The keymap
avoids key modes: resize keys are bound at the top level, and copy mode is
entered with `prefix+[` and keeps Rex's built-in tmux vi keys.

## Windows app shortcuts

The Windows app keeps its own `config.ini` beside `rex.exe`, at
`%LOCALAPPDATA%\Superlogical\Rex\config.ini`, and reads app-level shortcuts
from it. `list_next` and `list_prev` are empty by default, so lists such as
the "Go to Anything…" picker do not move with `ctrl+n` / `ctrl+p`. Set them
once in the app's Settings → Shortcuts, or add them under `[keybinds]`:

```ini
list_next = ctrl+n
list_prev = ctrl+p
```

`init.lua` cannot express these: the client offers no list navigation action
(`rex do list.next` fails), and app shortcuts take priority over configuration
bindings. Rex reads `config.ini` when the client starts, so a change needs a
client restart rather than `rex config reload`.
