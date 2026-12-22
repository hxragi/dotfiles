{
  flake.modules.nixos.logind = {
    services.acpid.enable = false;
  };
}
