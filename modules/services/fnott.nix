{
  flake.modules.homeManager.fnott =
    { config, ... }:
    let
      c = config.lib.stylix.colors;
      font = config.stylix.fonts.monospace.name;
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
            border-color = "${c.base07}ff";
            background = "${c.base00}ff";

            title-font = "${font}:size=11:weight=bold";
            title-color = "${c.base05}ff";
            summary-font = "${font}:size=10";
            summary-color = "${c.base04}ff";
            body-font = "${font}:size=10";
            body-color = "${c.base04}ff";

            default-timeout = 5;
            max-timeout = 10;
          };

          critical = {
            border-color = "${c.base08}ff";
          };
        };
      };
    };
}
