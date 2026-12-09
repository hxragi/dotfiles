{
  flake.modules = {
    nixos.localsend =
      { config, lib, ... }:
      let
        cfg = config.my.programs.localsend;
      in
      {
        options.my.programs.localsend.enable = lib.mkEnableOption "LocalSend firewall rules";

        config = lib.mkIf cfg.enable {
          my.firewall.extraInputRules = ''
            tcp dport 53317 accept
            udp dport 53317 accept
          '';
        };
      };

    homeManager.localsend = { pkgs, ... }: { home.packages = [ pkgs.localsend ]; };
  };
}
