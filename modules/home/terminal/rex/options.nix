{ lib, ... }:
{
  options.my.terminal.rex = {
    enable = lib.mkEnableOption "Rex terminal multiplexer configuration";

    configPath = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "/mnt/c/Users/example/AppData/Roaming/rex/init.lua";
      description = ''
        Absolute path to install init.lua at. Null installs it as
        ~/.config/rex/init.lua, where Rex reads it on macOS and Linux.

        Set this when Rex runs outside this Home Manager environment, such as
        the Windows app reading %APPDATA%\rex\init.lua from WSL. The file is
        installed as a regular file, because Windows cannot follow the store
        symlink Home Manager uses for XDG files.
      '';
    };

    cli = {
      package = lib.mkOption {
        type = lib.types.nullOr lib.types.package;
        default = null;
        description = ''
          Optional package that provides the rex command. The module does not
          install the Rex app or look inside its bundle: the app is a closed
          beta and its CLI only exists once the app is installed. Leave this
          null to manage init.lua only.
        '';
      };

      command = lib.mkOption {
        type = lib.types.str;
        default = "rex";
        example = "rex.exe";
        description = ''
          Command used by the activation hooks. It must be one executable name
          or path, not a command with arguments. Set it to rex.exe when the CLI
          lives on the Windows side of WSL.
        '';
      };

      skillSetup = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = ''
          Run `rex skill setup` after activation when the command is available.
          It installs into the home directory of the environment that owns the
          CLI, so enable this only when that environment is the one the agents
          run in. The Windows app invoked from WSL installs into the Windows
          home, not WSL's.
        '';
      };

      reload = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = ''
          Run `rex config reload` after linking when the command is available,
          so a running server picks up a changed init.lua.
        '';
      };
    };
  };
}
