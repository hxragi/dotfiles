{
  flake.modules.nixos.nscd = { lib, ... }: {
    services.nscd.enable = false;
    system.nssModules = lib.mkForce [ ];
  };
}
