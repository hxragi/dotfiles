# Initrd and CPU microcode baselines.
# - systemd initrd: default in nixpkgs 27.05 (scripted initrd removed).
# - Intel microcode: required for this host's 13th Gen Intel CPU.
# - Redistributable firmware: baseline firmware/microcode blobs from nixpkgs.
# - availableKernelModules: verified from running shinoa hardware (NVMe boot, USB xHCI).
_: {
  boot.initrd.availableKernelModules = [
    "nvme"
    "xhci_pci"
    "usbhid"
    "sd_mod"
  ];

  hardware.enableRedistributableFirmware = true;
  hardware.cpu.intel.updateMicrocode = true;
}
