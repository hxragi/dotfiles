_: {
  # DeepFilterNet replaced by HushMic (DPDFNet), which runs its own filter
  # chain as a user service (see modules/programs/hushmic.nix).
  # Only the microphone tweaks stay here.
  services.pipewire.wireplumber.extraConfig."10-fifine-mic" = {
    "monitor.alsa.rules" = [
      {
        matches = [ { "device.name" = "alsa_card.usb-3142_Fifine_Microphone-00"; } ];

        actions.update-props = {
          "api.alsa.soft-mixer" = true;
          "device.routes.default-source-volume" = 1.0;
        };
      }
    ];
  };
}
