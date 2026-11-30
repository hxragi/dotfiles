{
  config,
  lib,
  ...
}:
let
  inherit (config.my.theme) wallpaper;
  awwwBin = lib.getExe config.services.awww.package;
in
{
  services.awww.enable = true;

  systemd.user.services.awww-wallpaper = lib.mkIf (wallpaper != null) {
    Unit = {
      Description = "Set wallpaper via awww";
      After = [
        "awww.service"
        "graphical-session.target"
      ];
      Requires = [ "awww.service" ];
      PartOf = [ "graphical-session.target" ];
      ConditionEnvironment = "WAYLAND_DISPLAY";
    };

    Service = {
      Type = "oneshot";
      ExecStart = "${awwwBin} img ${lib.escapeShellArg wallpaper} --transition-type none";
      Restart = "on-failure";
      RestartSec = 1;
    };

    Install.WantedBy = [ "graphical-session.target" ];
  };
}
