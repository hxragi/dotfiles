{
  flake.modules.nixos.tailscale =
    { config, lib, ... }:
    let
      cfg = config.my.services.tailscale;
    in
    {
      options.my.services.tailscale.enable = lib.mkEnableOption "Tailscale VPN";

      config = lib.mkIf cfg.enable {
        services.tailscale.enable = true;

        networking.nftables.tables.tailscale = {
          family = "inet";
          content = ''
            chain input {
              type filter hook input priority filter + 10; policy accept;
              iifname "tailscale0" accept
              udp dport 41641 accept
            }
          '';
        };
      };
    };
}
