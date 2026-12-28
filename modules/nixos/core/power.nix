# Power management / thermals baseline (Intel laptop).
# Verified conflicts (local nixpkgs modules):
# - services.power-profiles-daemon conflicts with services.tlp and services.auto-cpufreq.
# - services.tlp.pd conflicts with services.power-profiles-daemon and services.tuned.ppdSupport.
# Baseline choice: PPD (desktop profile switching) + thermald (Intel) + upower (battery status).
# TLP/auto-cpufreq/tuned intentionally not enabled here.
_: {
  services = {
    thermald.enable = true;
    power-profiles-daemon.enable = true;
    upower.enable = true;
  };
}
