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

        my.firewall.extraInputRules = ''
          iifname "tailscale0" accept
          udp dport 41641 accept
        '';
      };
    };
}
