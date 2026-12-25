{
  palette,
  pkgs,
  wrapperModules,
}:
let
  c = palette.colors;
  font = palette.fonts.monospace;
  fontSize = palette.fonts.sizes.popups;
in
wrapperModules.fuzzel.wrap [
  { inherit pkgs; }
  {
    settings = {
      main = {
        font = "${font}:size=${toString fontSize}";
        width = 45;
        lines = 7;
        horizontal-pad = 15;
        vertical-pad = 15;
        inner-pad = 15;
        prompt = "run: ";
        icons-enabled = "no";
      };

      colors = {
        background = "${c.base00}ee";
        text = "${c.base05}ff";
        match = "${c.base07}ff";
        selection = "${c.base02}ff";
        selection-text = "${c.base05}ff";
        selection-match = "${c.base07}ff";
        border = "${c.base07}ff";
      };

      border = {
        width = 2;
        radius = 8;
      };
    };
  }
]
