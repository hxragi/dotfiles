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
      After = [ "awww.service" ];
      Requires = [ "awww.service" ];
      PartOf = [ "graphical-session.target" ];
    };

    Service = {
      Type = "oneshot";
      ExecStart = "${awwwBin} img ${lib.escapeShellArg wallpaper} --transition-type none";
    };

    Install.WantedBy = [ "graphical-session.target" ];
  };
}
