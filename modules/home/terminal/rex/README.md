# terminal.rex

Declarative half of the [Rex](https://www.superlogical.com/rex) terminal
multiplexer (Superlogical, closed beta).

## What is managed

- `init.lua`: the keybindings file. Rex reads it and never writes it.

  Every host deploys the same file, so the behavior is the same everywhere. By
  default it is installed at `~/.config/rex/init.lua` as a read-only store
  symlink, which is the path Rex uses on macOS and Linux. Set
  `my.terminal.rex.configPath` to install a regular file elsewhere, such as
  `%APPDATA%\rex\init.lua` for the Windows app, which cannot follow a symlink
  through `\\wsl.localhost`.

- Optional activation hooks, only when `my.terminal.rex.cli.command` is found
  on `PATH`:
  - `rex config reload --autostart=false` lets a running server pick up a
    changed `init.lua` without starting one.
  - `rex skill setup` keeps the Claude/Codex/OpenCode skill and hook entries
    current. It is opt-in because it writes into the home directory of the
    environment that owns the CLI.

- The CLI on `PATH`, only when `my.terminal.rex.cli.package` is set. The MacBook
  host wraps the executable inside the installed app bundle, trying both
  `Rex.app` and `Rex Beta.app`, so the hooks above work after a switch.

## What is not managed

The GUI app. Rex is a closed beta that is not available from a public download,
and on macOS the CLI ships inside the app bundle. There is no Homebrew cask and
no nixpkgs package, so this module does not install the app. It can still put
the bundle's executable on `PATH` through `cli.package`:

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

On Windows, use `rex.exe -- config check` or `rex.exe -- keymap`. The prefix is
a one-shot key mode: `ctrl+a` enters it, Escape leaves it, and one shortcut
leaves it automatically. Copy mode is entered with `prefix+[` and keeps Rex's
built-in tmux vi keys.

## Input method

`ctrl+a` selects the English (US) layout before it opens the prefix mode, on
macOS and on Windows alike, mirroring `terminal.tmux.inputMethod` on macOS. The
switch uses [im-select](https://github.com/daipeihust/im-select), which is
optional: `init.lua` skips the switch when it cannot find the executable, so the
prefix keeps working without it.

On macOS, install im-select with `brew install im-select` or from nixpkgs.
`init.lua` looks for `/opt/homebrew/bin/im-select`, `/usr/local/bin/im-select`,
`~/.nix-profile/bin/im-select`, and `/run/current-system/sw/bin/im-select`, then
selects `com.apple.keylayout.ABC`. No console window appears, so it runs the
executable directly.

The Windows build is not packaged here; install the x64 executable by hand:

```sh
mkdir -p /mnt/c/Users/<windows-user>/bin
curl -L -o /mnt/c/Users/<windows-user>/bin/im-select.exe \
  https://github.com/daipeihust/im-select/raw/master/win/out/x64/im-select.exe
```

`init.lua` looks for `%USERPROFILE%\bin\im-select.exe` while it loads. Windows
layouts are named by locale id: `1033` is English (US) and `2052` is Chinese
(Simplified). Only English is selected; switching back stays with the user's
usual input method shortcut.

The switch runs through `rex.exec.start` with `detach = true` instead of
`rex.exec`: waiting for the process costs about two seconds on Windows, which
would delay the prefix mode. The mode therefore opens at once and the layout
follows a moment later.

On Windows, `im-select.exe` is a console program, and starting one from Rex
allocates a console window that takes focus away from the client. `init.lua`
therefore writes `%USERPROFILE%\bin\rex-im-select.vbs` while it loads, and runs
it with `wscript.exe`: the script starts im-select with a hidden window, and
wscript itself is a GUI program, so no console appears.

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
