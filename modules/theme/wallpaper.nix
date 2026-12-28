# SSoT wallpaper asset option.
# Consumed by Noctalia and (later) Stylix/greeter without duplicating paths.
{ lib, ... }:
{
  options.theme.wallpaper = lib.mkOption {
    type = lib.types.path;
    default = ../../assets/wallpaper.svg;
    description = "Path to the declarative wallpaper asset.";
  };
}
