{
  config,
  lib,
  ...
}:
let
  p = (import ../../../lib/palette.nix).mocha;
  color = style: name: "0x${style}${lib.removePrefix "#" p.${name}}";
in
{
  config = lib.mkIf config.my.desktop.enable {
    services.displayManager.ly = {
      enable = true;
      settings = {
        bg = color "00" "base";
        fg = color "00" "text";
        border_fg = color "00" "mauve";
        error_bg = color "00" "base";
        error_fg = color "01" "red";
        clock = "%c";
        save_file_dir = "/var/cache/ly";
      };
    };

    systemd = {
      defaultUnit = "graphical.target";
      services.display-manager = {
        wantedBy = [ "graphical.target" ];
        serviceConfig.CacheDirectory = "ly";
      };
    };
  };
}
