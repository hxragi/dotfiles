{ lib, ... }:
{
  services.blocky = {
    enable = true;
    settings = {
      ports.dns = [
        "127.0.0.1:53"
        "[::1]:53"
      ];

      upstreams.groups.default = [
        "https://one.one.one.one/dns-query"
        "tcp-tls:one.one.one.one:853"
      ];

      bootstrapDns = [
        {
          upstream = "tcp-tls:one.one.one.one:853";
          ips = [
            "1.1.1.1"
            "1.0.0.1"
            "2606:4700:4700::1111"
            "2606:4700:4700::1001"
          ];
        }
      ];
    };
  };

  networking = {
    nameservers = [
      "127.0.0.1"
      "::1"
    ];

    networkmanager.dns = lib.mkDefault "none";
  };

  services.resolved.enable = false;
}
