{
  flake.modules.homeManager.swaybg =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      wallpaper = config.my.theme.wallpaper;
      swaybgBin = lib.getExe pkgs.swaybg;
    in
    {
      systemd.user.services.swaybg = lib.mkIf (wallpaper != null) {
        Unit = {
          Description = "Set wallpaper via swaybg";
          After = [ "graphical-session.target" ];
          PartOf = [ "graphical-session.target" ];
          ConditionEnvironment = "WAYLAND_DISPLAY";
        };

        Service = {
          Type = "simple";
          ExecStart = "${swaybgBin} -i ${lib.escapeShellArg wallpaper} -m fill";
          Restart = "on-failure";
          RestartSec = 1;
        };

        Install.WantedBy = [ "graphical-session.target" ];
      };
    };
}
