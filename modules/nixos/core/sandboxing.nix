# Sandboxing/MAC baseline (verified selection, local nixpkgs 2026-12):
# - AppArmor: security.apparmor.enable (+ apparmor-profiles) — SELECTED minimal MAC baseline.
# - Flatpak (services.flatpak, 1.18.6): DEFERRED (heavy: polkit/fuse/fontDir/xdg.portal assertion; portal/UX unresolved).
# - bubblewrap (0.13.1): available tool, not installed globally; pulled by consumers if selected.
{ lib, ... }:
{
  security.apparmor = {
    enable = true;
    killUnconfinedConfinables = lib.mkDefault false;
  };
}
