{ config, ... }:
let
  c = config.lib.stylix.colors;
in
{
  programs.fish.shellInit = ''
    set -g hydro_color_pwd ${c.base07}
    set -g hydro_color_git ${c.base0E}
    set -g hydro_color_error ${c.base08}
    set -g hydro_color_prompt ${c.base0B}
    set -g hydro_color_duration ${c.base03}

    set -g hydro_symbol_prompt "❯"
    set -g hydro_cmd_duration_threshold 2000
  '';
}
