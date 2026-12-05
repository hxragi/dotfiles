{
  config,
  pkgs,
  ...
}:
let
  themeName = "catppuccin-${config.catppuccin.flavor}-${config.catppuccin.accent}-standard";
in
{
  gtk = {
    enable = true;
    colorScheme = "dark";

    theme = {
      name = themeName;
      package = pkgs.catppuccin-gtk.override {
        accents = [ config.catppuccin.accent ];
        size = "standard";
        variant = config.catppuccin.flavor;
      };
    };

    gtk4.theme = config.gtk.theme;
  };
}
