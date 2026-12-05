{ config, ... }:
let
  inherit (config.my.theme) fonts;
in
{
  programs.foot = {
    enable = true;
    server.enable = true;

    settings = {
      main = {
        font = "${fonts.mono}:size=${toString fonts.size}";
        term = "xterm-256color";
      };

      colors-dark.alpha = 0.91;

      mouse.hide-when-typing = "yes";
    };
  };
}
