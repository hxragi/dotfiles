{
  flake.modules.nixos.networking = { lib, ... }: {
    networking.modemmanager.enable = lib.mkForce false;

    services = {
      bpftune.enable = true;

      resolved = {
        enable = true;

        settings.Resolve = {
          LLMNR = false;
          MulticastDNS = false;
          DNSSEC = "allow-downgrade";
          DNSOverTLS = "opportunistic";
          FallbackDNS = [
            "1.1.1.1#cloudflare-dns.com"
            "9.9.9.9#dns.quad9.net"
          ];
        };
      };
    };

    boot.kernel.sysctl = {
      "net.core.default_qdisc" = "fq";
      "net.ipv4.tcp_congestion_control" = "bbr";
    };
  };
}
