{
  lib,
  pkgs,
  ...
}:
{
  systemd.user.services.ironbar = {
    description = "Ironbar status bar";
    after = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    wantedBy = [ "graphical-session.target" ];
    unitConfig.ConditionEnvironment = "WAYLAND_DISPLAY";

    serviceConfig = {
      Type = "simple";
      ExecStart = lib.getExe pkgs.ironbar;
      Restart = "on-failure";
      RestartSec = 1;
    };
  };
}
