{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.terminal.rex;
in
{
  config = lib.mkIf cfg.enable {
    # Rex reads init.lua but never writes it, so a store symlink is safe.
    # force replaces the hand-written file on the first switch.
    xdg.configFile."rex/init.lua" = lib.mkIf (cfg.configPath == null) {
      source = ./init.lua;
      force = true;
    };

    # Write a real file rather than a symlink: the Windows app cannot follow
    # a symlink through \\wsl.localhost, and its config directory is outside
    # $HOME, so home.file/xdg.configFile cannot target it.
    home.activation.rexConfig = lib.mkIf (cfg.configPath != null) (
      lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        target=${lib.escapeShellArg cfg.configPath}
        ${pkgs.coreutils}/bin/mkdir -p "$(${pkgs.coreutils}/bin/dirname "$target")"
        temporary="$(${pkgs.coreutils}/bin/mktemp "''${target}.XXXXXX")"
        ${pkgs.coreutils}/bin/cp ${./init.lua} "$temporary"
        ${pkgs.coreutils}/bin/mv -f "$temporary" "$target"
      ''
    );
  };
}
