{
  lib,
  palette,
  pkgs,
  user,
  ...
}:
let
  c = palette.colors;
  font = "${palette.fonts.monospace}:size=${toString palette.fonts.sizes.terminal}";
in
{
  users.users.${user}.maid.file.xdg_config."foot/foot.ini".text = ''
    [main]
    font=${font}
    pad=16x16
    initial-window-size-chars=120x32
    login-shell=yes

    [scrollback]
    lines=10000

    [colors-dark]
    alpha=0.91
    foreground=${c.base05}
    background=${c.base00}
    selection-foreground=${c.base00}
    selection-background=${c.base05}
    regular0=${c.base00}
    regular1=${c.base08}
    regular2=${c.base0B}
    regular3=${c.base0A}
    regular4=${c.base0D}
    regular5=${c.base0E}
    regular6=${c.base0C}
    regular7=${c.base05}
    bright0=${c.base03}
    bright1=${c.base08}
    bright2=${c.base0B}
    bright3=${c.base0A}
    bright4=${c.base0D}
    bright5=${c.base0E}
    bright6=${c.base0C}
    bright7=${c.base07}
  '';

  systemd.user.services.foot = {
    description = "Foot terminal server";
    after = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    wantedBy = [ "graphical-session.target" ];
    unitConfig.ConditionEnvironment = "WAYLAND_DISPLAY";

    environment.PATH = lib.mkForce "/run/wrappers/bin:/home/${user}/.local/bin:/etc/profiles/per-user/${user}/bin:/nix/var/nix/profiles/default/bin:/run/current-system/sw/bin";

    serviceConfig = {
      Type = "simple";
      ExecStart = "${lib.getExe pkgs.foot} --server";
      Restart = "on-failure";
      RestartSec = 1;
    };
  };
}
