{ pkgs, ... }:
{
  services.gnome.gnome-user-share.enable = false;

  environment.gnome.excludePackages = [ pkgs.nautilus ];
}
