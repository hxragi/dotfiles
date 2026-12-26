{
  palette,
  pkgs,
  wrapperModules,
}:
let
  c = palette.colors;
  font = palette.fonts.sansSerif;
in
wrapperModules.fuzzel.wrap [
  { inherit pkgs; }
  {
    settings = {
      main = {
        font = "${font}:size=13";
        width = 38;
        lines = 7;
        horizontal-pad = 20;
        vertical-pad = 16;
        inner-pad = 10;
        prompt = "  ";
        icons-enabled = "yes";
        icon-theme = "MoreWaita";
      };

      colors = {
        background = "${c.base00}f2";
        text = "${c.base05}ff";
        match = "${c.base07}ff";
        selection = "${c.base01}ff";
        selection-text = "${c.base05}ff";
        selection-match = "${c.base07}ff";
        border = "${c.base02}ff";
      };

      border = {
        width = 1;
        radius = 10;
      };
    };
  }
]
