{
  flake.modules.nixos.desktop-base = { config, lib, ... }: {
    options.my.desktop.enable = lib.mkEnableOption "desktop environment";

    config = lib.mkIf config.my.desktop.enable {
      services = {
        graphical-desktop.enable = lib.mkForce false;
        orca.enable = lib.mkForce false;
        speechd.enable = lib.mkForce false;
      };

      fonts.enableDefaultPackages = lib.mkForce false;
      i18n.inputMethod.enable = false;
    };
  };
}
