{ pkgs, ... }:
{
  services.gnome.gnome-user-share.enable = false;

  environment = {
    systemPackages = [ pkgs.nautilus ];
    gnome.excludePackages = [ pkgs.nautilus ];
  };
}
