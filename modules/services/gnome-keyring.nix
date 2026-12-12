{
  flake.modules.nixos.gnome-keyring = { lib, ... }: {
    services.gnome.gnome-keyring.enable = lib.mkForce false;
    services.oo7.enable = true;
    security.pam.services.ly.oo7.enable = true;
  };
}
