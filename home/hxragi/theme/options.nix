{
  config,
  lib,
  ...
}:
{
  options.my.theme = {
    fonts = lib.mkOption {
      type = lib.types.attrsOf lib.types.anything;
      default = import ../../../lib/fonts.nix;
    };

    palette = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default =
        let
          palettes = import ../../../lib/palette.nix;
        in
        palettes.${config.catppuccin.flavor} or palettes.mocha;
      description = "Catppuccin color palette for the active flavor (currently only mocha is defined in lib/palette.nix; falls back to mocha).";
    };

    wallpaper = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = ../../../assets/wallpaper.png;
      description = "Path to the desktop and lockscreen wallpaper.";
    };
  };
}
