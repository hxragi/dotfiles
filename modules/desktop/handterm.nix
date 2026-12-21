{ inputs, ... }:
{
  flake.modules.homeManager.handterm =
    { config, pkgs, ... }:
    let
      c = config.lib.stylix.colors;
      font = config.stylix.fonts.monospace.name;
      fontSize = config.stylix.fonts.sizes.terminal;
    in
    {
      home.packages = [ inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.handterm ];

      xdg.configFile."handterm/config.toml".text = ''
        [style]
        background = "#${c.base00}"
        foreground = "#${c.base05}"
        cursor = "#${c.base06}"
        background_opacity = 0.91
        background_blur = 0
        font_family = "${font}"
        font_size = ${toString fontSize}.0

        [window]
        columns = 120
        rows = 32
        remember_window_size = false
        confirm_os_window_close = false
        decorations = false
        padding = 6.0
        position = "auto"

        [performance]
        repaint_delay_ms = 5
        input_delay_ms = 0
        sync_to_monitor = true

        [scrollback]
        lines = 10000
        smooth = true
        smooth_speed = 3.0
        scrollbar = true
      '';
    };
}
