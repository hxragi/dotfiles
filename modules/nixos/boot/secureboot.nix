{ pkgs, lib, ... }:
{
  # Secure Boot via lanzaboote (lzbt). Replaces stock systemd-boot install hook.
  # Enrollment workflow (manual, one-time):
  #   1. Boot with Secure Boot in Setup Mode (PK cleared).
  #   2. sudo sbctl create-keys
  #   3. nixos-rebuild boot --flake .#<host>  (installs signed lanzaboote stubs)
  #   4. sudo sbctl enroll-keys --microsoft   (keep MS keys for firmware/Option ROMs)
  #   5. Reboot and enable Secure Boot in firmware.
  # PKI bundle is persisted (see modules/nixos/persistence.nix) for impermanence safety.
  boot.loader.systemd-boot.enable = lib.mkForce false;

  boot.lanzaboote = {
    enable = true;
    # sbctl default path; persisted across impermanence.
    pkiBundle = "/var/lib/sbctl";
  };

  environment.systemPackages = [ pkgs.sbctl ];
}
