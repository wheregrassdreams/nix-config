{ ... }:
{
  imports = [
    ../modules/home/terminal/rex/options.nix
    ../modules/home/terminal/rex/config.nix
    ../modules/home/terminal/rex/cli.nix
    ../modules/home/terminal/rex/activation.nix
  ];

  home.username = "zane";
  home.homeDirectory = "/home/zane";
  home.stateVersion = "25.11";

  my.terminal.rex = {
    enable = true;
    configPath = "/home/zane/nix-config/.rex-test/.test-output/rex/init.lua";
    cli.command = "rex.exe";
  };
}
