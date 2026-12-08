{ inputs, ... }: {
  imports = [ inputs.nix-topology.flakeModule ];

  flake-file.inputs.nix-topology = {
    url = "github:oddlama/nix-topology";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.modules.nixos.topology = {
    imports = [ inputs.nix-topology.nixosModules.default ];
  };

  perSystem = {
    topology.modules = [
      (
        { config, ... }:
        let
          inherit (config.lib.topology) mkInternet mkRouter mkConnection;
        in
        {
          nodes = {
            internet = mkInternet { connections = mkConnection "router-ax3000t" "wan"; };

            router-ax3000t = mkRouter "Xiaomi AX3000T" {
              info = "OpenWrt 25.12.5 (mediatek/filogic) · 192.168.2.1";
              interfaceGroups = [
                [ "wan" ]
                [
                  "lan1"
                  "lan2"
                  "lan3"
                ]
              ];
              connections = {
                lan1 = mkConnection "shinoa" "enp64s0";
              };
            };
          };
        }
      )
    ];
  };
}
