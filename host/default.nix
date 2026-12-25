{
  config,
  host,
  lib,
  sources,
  user,
  wrappers,
  ...
}:
{
  imports = [
    (sources.disko + "/module.nix")
    (sources.preservation + "/module.nix")
    (sources.sops-nix + "/modules/sops")
    (import sources.nix-maid).nixosModules.default
    (sources.nixos-facter-modules + "/modules/nixos/facter.nix")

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

  environment.systemPackages = builtins.attrValues wrappers;

  programs.fish.enable = true;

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
      shell = wrappers.fish;
      hashedPasswordFile = config.sops.secrets."${user}-password".path;
    };
  };

  system.stateVersion = "26.05";
}
