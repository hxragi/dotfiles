{
  flake.modules.nixos.firewall =
    { config, lib, ... }:
    {
      options.my.firewall.extraInputRules = lib.mkOption {
        type = lib.types.lines;
        default = "";
        description = "Extra nftables rules appended to the base input chain";
      };

      config = {
        boot.kernelModules = [
          "nf_tables"
          "nft_ct"
          "nft_fib"
          "nft_fib_inet"
          "nft_fib_ipv4"
          "nft_fib_ipv6"
          "nft_chain_nat"
          "nft_nat"
          "nft_masq"
          "nft_reject"
          "nft_reject_inet"
        ];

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
                  ${config.my.firewall.extraInputRules}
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
      };
    };
}
