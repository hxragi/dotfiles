{
  config,
  host,
  lib,
  pkgs,
  sources,
  user,
  ...
}:
{
  imports = [
    (import sources.disko).nixosModules.disko
    (import sources.preservation).nixosModules.preservation
    (import sources.sops-nix).nixosModules.sops
    (import sources.nix-maid).nixosModules.default
    (import sources.nixos-facter-modules).nixosModules.facter

    ./hardware.nix
    ./disko.nix
    ./fifine.nix
    ./preservation.nix
  ]
  ++ lib.optional (builtins.pathExists ../private/hosts/shinoa.nix) ../private/hosts/shinoa.nix;

  facter.reportPath = ./facter.json;

  networking = {
    hostName = lib.mkDefault host;
    useNetworkd = true;
    useDHCP = lib.mkForce false;
  };

  sops = {
    defaultSopsFile = ../secrets/secrets.yaml;
    age.keyFile = "/persist/var/lib/sops-nix/key.txt";
    secrets."${user}-password".neededForUsers = true;
  };

  users = {
    mutableUsers = false;
    manageLingering = false;

    users.${user} = {
      isNormalUser = true;
      extraGroups = [
        "wheel"
        "podman"
        "audio"
      ];
      shell = pkgs.fish;
      hashedPasswordFile = config.sops.secrets."${user}-password".path;
    };
  };

  system.stateVersion = "26.05";
}
