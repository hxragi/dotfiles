{
  lib,
  palette,
  pkgs,
  ...
}:
let
  swaybgBin = lib.getExe pkgs.swaybg;
in
{
  environment.systemPackages = [ pkgs.swaybg ];

  systemd.user.services.swaybg = {
    description = "Set wallpaper via swaybg";
    after = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    wantedBy = [ "graphical-session.target" ];
    unitConfig.ConditionEnvironment = "WAYLAND_DISPLAY";

    serviceConfig = {
      Type = "simple";
      ExecStart = "${swaybgBin} -i ${lib.escapeShellArg palette.wallpaper} -m fill";
      Restart = "on-failure";
      RestartSec = 1;
    };
  };
}
