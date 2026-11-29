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
      default = (import ../../../lib/palette.nix).${config.catppuccin.flavor};
    };

    wallpaper = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = ../../../assets/wallpaper.png;
      description = "Path to the desktop and lockscreen wallpaper.";
    };
  };
}
