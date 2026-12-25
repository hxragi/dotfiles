{ lib, ... }:
{
  networking.modemmanager.enable = lib.mkForce false;

  systemd.network = {
    enable = true;
    wait-online.enable = false;

    networks."10-wired" = {
      matchConfig.Name = "en*";
      DHCP = "yes";
    };
  };

  services = {
    bpftune.enable = true;

    resolved = {
      enable = true;

      settings.Resolve = {
        LLMNR = false;
        MulticastDNS = false;
        DNSSEC = false;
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
}
