{
  imports = [
    ./btrfs.nix
    ./fifine.nix
    ./graphics.nix
    ./hardware.nix
    ./impermanence.nix
    ./kernel.nix
    ./locale.nix
    ./networking.nix
    ./nvidia-prime.nix
    ./secrets.nix
    ./state-version.nix
    ./user.nix
  ];

  my = {
    desktop.enable = true;
    hardware = {
      audio.enable = true;
      bluetooth.enable = true;
    };
    laptop.enable = true;
    programs = {
      battlenet.enable = true;
      localsend.enable = true;
      steam.enable = true;
    };
    services.tailscale.enable = false;
    virtualisation.podman.enable = true;
  };
}
