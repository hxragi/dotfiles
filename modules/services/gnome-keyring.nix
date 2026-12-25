{ lib, ... }:
{
  services = {
    gnome.gnome-keyring.enable = lib.mkForce false;
    oo7.enable = true;
  };
  security.pam.services.ly.oo7.enable = true;
}
