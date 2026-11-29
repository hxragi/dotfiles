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
  };
}
