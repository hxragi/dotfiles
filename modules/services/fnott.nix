{
  lib,
  pkgs,
  ...
}:
{
  systemd.user.services.fnott = {
    description = "Fnott Wayland notification daemon";
    after = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    wantedBy = [ "graphical-session.target" ];
    unitConfig.ConditionEnvironment = "WAYLAND_DISPLAY";

    serviceConfig = {
      Type = "simple";
      ExecStart = lib.getExe pkgs.fnott;
      Restart = "on-failure";
      RestartSec = 1;
    };
  };
}
