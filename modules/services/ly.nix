{
  flake.modules.nixos.ly =
    { config, lib, ... }:
    let
      c = config.lib.stylix.colors;
      color = style: hex: "0x${style}${hex}";
    in
    {
      config = lib.mkIf config.my.desktop.enable {
        services.displayManager.ly = {
          enable = true;
          settings = {
            bg = color "00" c.base00;
            fg = color "00" c.base05;
            border_fg = color "00" c.base0E;
            error_bg = color "00" c.base00;
            error_fg = color "01" c.base08;
            clock = "%c";
            save_file_dir = "/var/cache/ly";
            session_log = null;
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
    };
}
