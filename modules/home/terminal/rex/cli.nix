{ config, lib, ... }:
let
  cfg = config.my.terminal.rex;
in
{
  config = lib.mkIf (cfg.enable && cfg.cli.package != null) {
    home.packages = [ cfg.cli.package ];
  };
}
