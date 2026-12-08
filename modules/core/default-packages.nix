{
  flake.modules.nixos.default-packages = { lib, ... }: {
    environment.defaultPackages = lib.mkForce [ ];

    system = {
      disableInstallerTools = true;
      systemBuilderArgs = {
        localeArchive = lib.mkForce null;
        perl = lib.mkForce null;
      };
    };
  };
}
