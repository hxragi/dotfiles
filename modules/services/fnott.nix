{
  lib,
  palette,
  pkgs,
  user,
  ...
}:
let
  c = palette.colors;
  font = palette.fonts.sansSerif;
in
{
  users.users.${user}.maid.file.xdg_config."fnott/fnott.ini".text = ''
    [main]
    anchor=top-right
    edge-margin-vertical=8
    edge-margin-horizontal=8
    notification-margin=6
    padding-vertical=12
    padding-horizontal=16
    max-width=360
    max-height=120
    border-size=1
    border-radius=10
    background=${c.base00}ff
    border-color=${c.base02}ff
    title-font=${font}:size=11:weight=bold
    title-color=${c.base05}ff
    summary-font=${font}:size=10
    summary-color=${c.base04}ff
    body-font=${font}:size=10
    body-color=${c.base04}ff
    default-timeout=5
    max-timeout=10

    [critical]
    border-color=${c.base08}ff
  '';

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
