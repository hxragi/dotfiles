{
  flake.modules = {
    nixos.theme = {
      imports = [ ./_theme-common.nix ];
    };

    homeManager.theme = { config, pkgs, ... }: {
      imports = [ ./_theme-common.nix ];
      home.packages = [ pkgs.matugen ];

      home.pointerCursor = {
        inherit (config.my.theme.cursor) package name size;
        gtk.enable = true;
        x11.enable = true;
      };
    };
  };
}
