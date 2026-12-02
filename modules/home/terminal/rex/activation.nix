{ config, lib, ... }:
let
  cfg = config.my.terminal.rex;
  command = lib.escapeShellArg cfg.cli.command;
  hasCommand = "command -v ${command} >/dev/null 2>&1";
in
{
  config = lib.mkIf cfg.enable {
    home.activation.rexSkillSetup = lib.mkIf cfg.cli.skillSetup (
      lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        if ${hasCommand}; then
          run ${command} skill setup || echo "rex: skill setup failed; run '${cfg.cli.command} skill setup' by hand" >&2
        fi
      ''
    );

    home.activation.rexConfigReload = lib.mkIf cfg.cli.reload (
      lib.hm.dag.entryAfter [ "linkGeneration" ] ''
        if ${hasCommand}; then
          run ${command} config reload --autostart=false || verboseEcho "rex: no running server, config loads at next start"
        fi
      ''
    );
  };
}
