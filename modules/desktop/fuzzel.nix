{ inputs, ... }: {
  flake.modules.homeManager.fuzzel =
    { config, pkgs, ... }:
    let
      c = config.my.theme.colors;
      font = config.my.theme.fonts.monospace.name;
      fontSize = config.my.theme.fonts.sizes.popups;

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
              background = "${c.background}ee";
              text = "${c.on_surface}ff";
              match = "${c.primary}ff";
              selection = "${c.surface_container_high}ff";
              selection-text = "${c.on_surface}ff";
              selection-match = "${c.primary}ff";
              border = "${c.primary}ff";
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
      home.packages = [ wrappedFuzzel ];
    };
}
