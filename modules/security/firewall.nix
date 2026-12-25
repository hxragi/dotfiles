_: {
  networking = {
    firewall.enable = false;

    nftables = {
      enable = true;

      tables.base = {
        family = "inet";
        content = ''
          chain input {
            type filter hook input priority filter; policy drop;
            iifname "lo" accept
            ct state established,related accept
            ct state invalid drop
            ip protocol icmp accept
            meta l4proto ipv6-icmp accept
          }

          chain forward {
            type filter hook forward priority filter; policy drop;
          }

          chain output {
            type filter hook output priority filter; policy accept;
          }
        '';
      };
    };
  };
}
