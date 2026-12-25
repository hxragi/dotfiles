{
  palette,
  pkgs,
  sources,
  ...
}:
{
  imports = [ (import sources.stylix).nixosModules.stylix ];

  stylix = {
    enable = true;
    enableReleaseChecks = false;
    autoEnable = true;
    polarity = "dark";
    image = palette.wallpaper;
    base16Scheme = "${pkgs.base16-schemes}/share/themes/vesper.yaml";

    cursor = {
      package = pkgs.bibata-cursors;
      name = palette.cursor.name;
      size = palette.cursor.size;
    };

    fonts = {
      sansSerif = {
        package = pkgs.geist-font;
        name = palette.fonts.sansSerif;
      };

      monospace = {
        package = pkgs.nerd-fonts.iosevka-term;
        name = palette.fonts.monospace;
      };

      serif = {
        package = pkgs.ibm-plex;
        name = palette.fonts.serif;
      };

      emoji = {
        package = pkgs.noto-fonts-color-emoji;
        name = palette.fonts.emoji;
      };

      inherit (palette.fonts) sizes;
    };
  };
}
