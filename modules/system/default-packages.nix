{ lib, ... }:
{
  environment.defaultPackages = lib.mkForce [ ];
  services.speechd.enable = false;

  system = {
    disableInstallerTools = true;
    systemBuilderArgs = {
      localeArchive = lib.mkForce null;
      perl = lib.mkForce null;
    };
  };
}
