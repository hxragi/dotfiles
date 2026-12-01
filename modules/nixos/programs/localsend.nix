{
  config,
  lib,
  ...
}:
let
  cfg = config.my.programs.localsend;
in
{
  options.my.programs.localsend.enable = lib.mkEnableOption "LocalSend firewall rules";

  config = lib.mkIf cfg.enable {
    networking.firewall = {
      allowedTCPPorts = [ 53317 ];
      allowedUDPPorts = [ 53317 ];
    };
  };
}
