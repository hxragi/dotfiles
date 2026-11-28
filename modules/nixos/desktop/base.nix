{ lib, ... }: {
  services = {
    graphical-desktop.enable = lib.mkForce false;
    orca.enable = lib.mkForce false;
    speechd.enable = lib.mkForce false;
  };

  fonts.enableDefaultPackages = lib.mkForce false;
  i18n.inputMethod.enable = false;
}
