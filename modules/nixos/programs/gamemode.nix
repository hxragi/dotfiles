{
  config,
  lib,
  ...
}:
let
  cfg = config.my.programs.gamemode;
in
{
  options.my.programs.gamemode.enable = lib.mkEnableOption "GameMode";

  config = lib.mkIf cfg.enable {
    programs.gamemode.enable = true;
  };
}
