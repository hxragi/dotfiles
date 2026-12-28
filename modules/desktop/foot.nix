{
  flake.modules.homeManager.foot =
    { config, ... }:
    let
      c = config.my.theme.colors;
      font = config.my.theme.fonts.monospace.name;
      fontSize = config.my.theme.fonts.sizes.terminal;
    in
    {
      programs.foot = {
        enable = true;
        server.enable = true;

        settings = {
          main = {
            font = "${font}:size=${toString fontSize}";
            pad = "6x6";
            initial-window-size-chars = "120x32";
          };

          scrollback = {
            lines = 10000;
          };

          colors-dark = {
            alpha = 0.91;
            background = c.background;
            foreground = c.on_surface;
            cursor = "${c.background} ${c.on_surface}";
            selection-foreground = c.on_primary;
            selection-background = c.primary;

            regular0 = c.surface_container;
            regular1 = c.error;
            regular2 = c.secondary;
            regular3 = c.tertiary;
            regular4 = c.primary;
            regular5 = c.secondary;
            regular6 = c.tertiary;
            regular7 = c.on_surface;

            bright0 = c.outline;
            bright1 = c.error;
            bright2 = c.secondary;
            bright3 = c.tertiary;
            bright4 = c.primary;
            bright5 = c.secondary;
            bright6 = c.tertiary;
            bright7 = c.on_surface;
          };
        };
      };
    };
}
