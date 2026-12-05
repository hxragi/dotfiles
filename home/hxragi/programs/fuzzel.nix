{ config, ... }:
let
  inherit (config.my.theme) fonts;
in
{
  programs.fuzzel = {
    enable = true;

    settings = {
      main = {
        font = "${fonts.mono}:size=${toString fonts.scale}";
        width = 45;
        lines = 7;
        horizontal-pad = 15;
        vertical-pad = 15;
        inner-pad = 15;
        prompt = "run: ";
        icons-enabled = "no";
      };

      border = {
        width = 2;
        radius = 8;
      };
    };
  };
}
