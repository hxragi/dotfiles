{ inputs, ... }: {
  flake.modules.nixos.battlenet =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.my.programs.battlenet;
    in
    {
      options.my.programs.battlenet.enable = lib.mkEnableOption "Battle.net";

      config = lib.mkIf cfg.enable {
        environment.systemPackages = [
          inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.battlenet
          pkgs.umu-launcher
          pkgs.winetricks
        ];
      };
    };
}
