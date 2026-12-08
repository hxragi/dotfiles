{ inputs, ... }: {
  flake.modules.homeManager.fuzzel =
    { config, pkgs, ... }:
    let
      c = config.lib.stylix.colors;
      font = config.stylix.fonts.monospace.name;
      fontSize = config.stylix.fonts.sizes.popups;

      wrappedFuzzel = inputs.nix-wrapper-modules.wrappers.fuzzel.wrap [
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
      ];
    in
    {
      stylix.targets.fuzzel.enable = false;
      home.packages = [ wrappedFuzzel ];
    };
}
