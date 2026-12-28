# Browser theming from SSoT (`config.theme`).
# - Chromium / Helium: declarative managed policy with BrowserThemeColor.
# - Firefox-family: exposes stock `pkgs.firefox-gnome-theme` assets for profile wiring.
{
  config,
  pkgs,
  ...
}:
let
  cfg = config.theme;
  p = cfg.palette;
in
{
  environment.etc = {
    "chromium/policies/managed/theme.json".text = builtins.toJSON {
      BrowserThemeColor = p.base00;
    };

    "firefox-gnome-theme".source = pkgs.firefox-gnome-theme;
  };
}
