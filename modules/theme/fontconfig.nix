# Fontconfig configuration derived from the SSoT theme module.
# Verified against local nixpkgs nixos/modules/config/fonts/fontconfig.nix.
{
  config,
  ...
}:
let
  f = config.theme.fonts;
in
{
  imports = [ ./default.nix ];

  fonts = {
    packages = [
      f.sans.package
      f.serif.package
      f.mono.package
      f.monoAlt.package
      f.emoji.package
    ];

    fontconfig = {
      enable = true;
      antialias = true;

      defaultFonts = {
        sansSerif = [
          f.sans.name
          f.emoji.name
        ];
        serif = [
          f.serif.name
          f.emoji.name
        ];
        monospace = [
          f.mono.name
          f.monoAlt.name
          f.emoji.name
        ];
        emoji = [ f.emoji.name ];
      };

      hinting = {
        enable = true;
        style = "slight";
      };

      subpixel = {
        rgba = "rgb";
        lcdfilter = "default";
      };
    };
  };
}
