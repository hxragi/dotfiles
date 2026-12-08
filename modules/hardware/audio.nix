{ inputs, ... }: {
  flake-file.inputs.musnix = {
    url = "github:musnix/musnix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.modules.nixos.audio =
    { config, lib, ... }:
    let
      cfg = config.my.hardware.audio;
    in
    {
      imports = [ inputs.musnix.nixosModules.musnix ];

      options.my.hardware.audio.enable = lib.mkEnableOption "PipeWire audio stack";

      config = lib.mkIf cfg.enable {
        musnix.enable = true;
        powerManagement.cpuFreqGovernor = lib.mkForce null;

        security.rtkit.enable = true;

        security.pam.loginLimits = [
          {
            domain = "@audio";
            type = "-";
            item = "rtprio";
            value = "95";
          }
          {
            domain = "@audio";
            type = "-";
            item = "memlock";
            value = "unlimited";
          }
        ];

        hardware.alsa.enablePersistence = true;

        services.pipewire = {
          enable = true;
          alsa.enable = true;
          pulse.enable = true;

          wireplumber.extraConfig."10-bluez" = {
            "monitor.bluez.properties" = {
              "bluez5.enable-sbc-xq" = true;
              "bluez5.codecs" = [
                "sbc_xq"
                "ldac"
                "aac"
                "sbc"
              ];
            };
          };
        };
      };
    };
}
