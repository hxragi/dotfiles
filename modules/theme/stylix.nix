# Wire Stylix NixOS module to the SSoT theme module.
# Explicit `base16Scheme` prevents IFD wallpaper palette generation.
{
  config,
  lib,
  ...
}:
let
  cfg = config.theme;
  stripHash = lib.removePrefix "#";
in
{
  imports = [
    ./browsers.nix
    ./default.nix
    ./nixvim.nix
    ./terminals.nix
  ];

  stylix = {
    enable = true;
    autoEnable = true;
    inherit (cfg) polarity;
    image = cfg.wallpaper;

    base16Scheme = {
      system = "base16";
      name = cfg.scheme;
      author = "SSoT";
      variant = cfg.polarity;
    }
    // lib.mapAttrs (_: stripHash) cfg.palette;

    opacity = {
      inherit (cfg.opacity) terminal popups desktop;
    };

    cursor = {
      inherit (cfg.cursor) name package size;
    };

    icons = {
      enable = true;
      inherit (cfg.icons) package;
      dark = cfg.icons.name;
      light = cfg.icons.lightName;
    };

    # Stylix owns static GTK theming (no Noctalia runtime GTK mutations).
    targets.gtk.enable = true;

    # Stylix owns static Qt theming (single qtct platform theme path).
    targets.qt = {
      enable = true;
      platform = "qtct";
    };
  };
}
