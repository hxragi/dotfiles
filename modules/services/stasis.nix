{
  lib,
  pkgs,
  ...
}:
let
  stasisBin = lib.getExe pkgs.stasis;
in
{
  environment.systemPackages = [ pkgs.stasis ];

  systemd.user.services.stasis = {
    description = "Stasis Wayland idle manager";
    after = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    wantedBy = [ "graphical-session.target" ];
    unitConfig.ConditionEnvironment = "WAYLAND_DISPLAY";

    serviceConfig = {
      Type = "simple";
      ExecStart = stasisBin;
      Restart = "on-failure";
      RestartSec = 1;
    };
  };
}
