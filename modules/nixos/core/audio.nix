# Audio stack: PipeWire + WirePlumber.
# restartIfChanged=false avoids dropping active audio sessions on nixos-rebuild switch.
{ lib, ... }:
{
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
    # JACK emulation intentionally not enabled (module warns: global impurity via LD_LIBRARY_PATH).
    wireplumber.enable = true;
  };

  systemd.user.services = {
    pipewire.restartIfChanged = lib.mkDefault false;
    pipewire-pulse.restartIfChanged = lib.mkDefault false;
    wireplumber.restartIfChanged = lib.mkDefault false;
  };
}
