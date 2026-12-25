{ pkgs, ... }:
{
  environment = {
    systemPackages = [ pkgs.nautilus ];
    gnome.excludePackages = [ pkgs.nautilus ];
  };
}
