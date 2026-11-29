{ config, ... }:
let
  inherit (config.my.theme) fonts;
in
{
  programs.foot.settings.main = {
    font = "${fonts.mono}:size=${toString fonts.size}";
  };
}
