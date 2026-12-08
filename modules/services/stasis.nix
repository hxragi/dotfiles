{
  flake.modules.homeManager.stasis =
    { lib, pkgs, ... }:
    let
      stasisBin = lib.getExe pkgs.stasis;
      hyprlock = lib.getExe pkgs.hyprlock;
      pidof = lib.getExe' pkgs.procps "pidof";
      lockCmd = "${pidof} hyprlock || ${hyprlock}";
    in
    {
      home.packages = [ pkgs.stasis ];

      xdg.configFile."stasis/stasis.rune".text = ''
        default:
          enable_loginctl_integration true
          enable_dbus_inhibit true
          prepare_sleep_command "${lockCmd}"

          lock_screen:
            timeout 300
            command "${lockCmd}"
          end
        end
      '';

      systemd.user.services.stasis = {
        Unit = {
          Description = "Stasis Wayland idle manager";
          After = [ "graphical-session.target" ];
          PartOf = [ "graphical-session.target" ];
          ConditionEnvironment = "WAYLAND_DISPLAY";
        };

        Service = {
          Type = "simple";
          ExecStart = stasisBin;
          Restart = "on-failure";
          RestartSec = 1;
        };

        Install.WantedBy = [ "graphical-session.target" ];
      };
    };
}
