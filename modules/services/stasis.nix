{
  lib,
  pkgs,
  user,
  ...
}:
let
  stasisBin = lib.getExe pkgs.stasis;
  hyprlock = lib.getExe pkgs.hyprlock;
  pidof = lib.getExe' pkgs.procps "pidof";
  lockCmd = "${pidof} hyprlock || ${hyprlock}";
in
{
  environment.systemPackages = [ pkgs.stasis ];

  users.users.${user}.maid.file.xdg_config."stasis/stasis.rune".text = ''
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
