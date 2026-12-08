{ lib, pkgs, ... }: {
  services.pipewire = {
    wireplumber.extraConfig."10-fifine-mic" = {
      "monitor.alsa.rules" = [
        {
          matches = [ { "device.name" = "alsa_card.usb-3142_Fifine_Microphone-00"; } ];

          actions.update-props = {
            "api.alsa.soft-mixer" = true;
            "device.routes.default-source-volume" = 1.0;
          };
        }
        {
          matches = [ { "node.name" = "alsa_input.usb-3142_Fifine_Microphone-00.mono-fallback"; } ];

          actions.update-props = {
            "priority.session" = 1;
            "priority.driver" = 1;
            "node.latency" = "512/48000";
            "node.lock-quantum" = true;
          };
        }
      ];
    };
    configPackages = [
      (pkgs.writeTextDir "share/pipewire/filter-chain.conf.d/10-fifine-deepfilternet.conf" (
        builtins.toJSON {
          "context.modules" = [
            {
              name = "libpipewire-module-filter-chain";
              args = {
                "node.description" = "Fifine Noise Canceling";
                "media.name" = "Fifine Noise Canceling";
                "filter.graph" = {
                  nodes = [
                    {
                      type = "ladspa";
                      name = "deepfilter";
                      plugin = "${pkgs.deepfilternet}/lib/ladspa/libdeep_filter_ladspa.so";
                      label = "deep_filter_mono";
                    }
                    {
                      type = "builtin";
                      name = "gain";
                      label = "mixer";
                      control = {
                        "Gain 1" = 2.2;
                      };
                    }
                  ];
                  links = [
                    {
                      output = "deepfilter:Audio Out";
                      input = "gain:In 1";
                    }
                  ];
                  inputs = [ "deepfilter:Audio In" ];
                  outputs = [ "gain:Out" ];
                };
                "capture.props" = {
                  "node.name" = "capture.deepfilternet_source";
                  "node.passive" = true;
                  "state.restore-props" = false;
                  "audio.channels" = 1;
                  "audio.position" = [ "MONO" ];
                  "audio.rate" = 48000;
                  "stream.dont-remix" = true;
                  "target.object" = "alsa_input.usb-3142_Fifine_Microphone-00.mono-fallback";
                };
                "playback.props" = {
                  "node.name" = "deepfilternet_source";
                  "media.class" = "Audio/Source";
                  "state.restore-props" = false;
                  "audio.channels" = 1;
                  "audio.position" = [ "MONO" ];
                  "audio.rate" = 48000;
                  "priority.session" = 2500;
                  "priority.driver" = 2500;
                };
              };
            }
          ];
        }
      ))
    ];
  };

  systemd.user.services.fifine-deepfilternet = {
    description = "Fifine DeepFilterNet PipeWire Filter Chain";
    after = [ "pipewire.service" ];
    requires = [ "pipewire.service" ];
    partOf = [ "pipewire.service" ];
    wantedBy = [ "pipewire.service" ];
    serviceConfig = {
      ExecStart = "${lib.getExe' pkgs.pipewire "pipewire"} -c filter-chain.conf";
      Nice = -11;
      LimitRTPRIO = 95;
      LimitMEMLOCK = "infinity";
      MemorySwapMax = 0;
      Restart = "on-failure";
      RestartSec = 2;
    };
  };
}
