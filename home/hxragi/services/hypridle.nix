{
  config,
  lib,
  pkgs,
  ...
}:
let
  niri = lib.getExe config.programs.niri.package;
  hyprlock = lib.getExe pkgs.hyprlock;
  pidof = lib.getExe' pkgs.procps "pidof";
  loginctl = lib.getExe' pkgs.systemd "loginctl";
in
{
  services.hypridle = {
    enable = true;

    settings = {
      general = {
        lock_cmd = "${pidof} hyprlock || ${hyprlock}";
        before_sleep_cmd = "${loginctl} lock-session";
        after_sleep_cmd = "${niri} msg action power-on-monitors";
        ignore_dbus_inhibit = false;
        ignore_systemd_inhibit = false;
      };

      listener = [
        {
          timeout = 300;
          on-timeout = "${loginctl} lock-session";
        }
      ];
    };
  };
}
