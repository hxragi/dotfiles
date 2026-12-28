{
  flake.modules.nixos.ly =
    { config, lib, ... }:
    let
      c = config.my.theme.colors;
      color = style: hex: "0x${style}${hex}";
    in
    {
      config = lib.mkIf config.my.desktop.enable {
        services.displayManager.ly = {
          enable = true;
          settings = {
            bg = color "00" c.background;
            fg = color "00" c.on_surface;
            border_fg = color "00" c.primary;
            error_bg = color "00" c.background;
            error_fg = color "01" c.error;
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
