{
  flake.modules.nixos.laptop-power =
    { config, lib, ... }:
    let
      cfg = config.my.laptop;
    in
    {
      options.my.laptop.enable = lib.mkEnableOption "Laptop power management";

      config = lib.mkIf cfg.enable {
        services = {
          thermald.enable = true;
          tuned = {
            enable = true;
            ppdSupport = true;
          };
        };

        programs.coolercontrol.enable = true;
      };
    };
}
