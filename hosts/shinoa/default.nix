{
  imports = [
    ./fifine.nix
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
    hardware = {
      audio.enable = true;
      bluetooth.enable = true;
    };
    laptop.enable = true;
    programs = {
      gamemode.enable = true;
      steam.enable = true;
    };
    services.tailscale.enable = true;
    virtualisation.podman.enable = true;
  };
}
