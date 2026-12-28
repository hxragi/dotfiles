{
  flake.modules.homeManager.fnott =
    { config, ... }:
    let
      c = config.my.theme.colors;
      font = config.my.theme.fonts.monospace.name;
    in
    {
      services.fnott = {
        enable = true;

        settings = {
          main = {
            output = "";
            anchor = "top-right";
            edge-margin-vertical = 8;
            edge-margin-horizontal = 8;
            notification-margin = 6;
            padding-vertical = 10;
            padding-horizontal = 12;

            max-width = 360;
            max-height = 120;

            border-size = 2;
            border-radius = 8;
            border-color = "${c.primary}ff";
            background = "${c.background}ff";

            title-font = "${font}:size=11:weight=bold";
            title-color = "${c.on_surface}ff";
            summary-font = "${font}:size=10";
            summary-color = "${c.on_surface_variant}ff";
            body-font = "${font}:size=10";
            body-color = "${c.on_surface_variant}ff";

            default-timeout = 5;
            max-timeout = 10;
          };

          critical = {
            border-color = "${c.error}ff";
          };
        };
      };
    };
}
