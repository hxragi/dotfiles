{
  flake.modules.nixos.podman =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.my.virtualisation.podman;
    in
    {
      options.my.virtualisation.podman.enable = lib.mkEnableOption "Podman container runtime";

      config = lib.mkIf cfg.enable {
        boot.kernelModules = [
          "bridge"
          "overlay"
          "veth"
        ];

        virtualisation.podman = {
          enable = true;
          dockerCompat = true;
          dockerSocket.enable = true;
          defaultNetwork.settings.dns_enabled = true;
        };

        environment.systemPackages = [ pkgs.docker-compose ];
      };
    };
}
