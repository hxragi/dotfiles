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
    desktop.enable = true;
    hardware = {
      audio.enable = true;
      bluetooth.enable = true;
    };
    laptop.enable = true;
    programs = {
      battlenet.enable = true;
      gamemode.enable = true;
      localsend.enable = true;
      steam.enable = true;
    };
    services.tailscale.enable = true;
    virtualisation.podman.enable = true;
  };
}
