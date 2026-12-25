{
  lib,
  pkgs,
  ...
}:
{
  systemd.user.services.foot = {
    description = "Foot terminal server";
    after = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    wantedBy = [ "graphical-session.target" ];
    unitConfig.ConditionEnvironment = "WAYLAND_DISPLAY";

    serviceConfig = {
      Type = "simple";
      ExecStart = "${lib.getExe pkgs.foot} --server";
      Restart = "on-failure";
      RestartSec = 1;
    };
  };
}
