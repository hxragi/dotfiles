# Bootloader: systemd-boot with memtest86+ EFI entry.
# Secure boot (lanzaboote) is handled in a separate module.
_: {
  boot.loader.systemd-boot = {
    enable = true;
    memtest86.enable = true;
  };
}
