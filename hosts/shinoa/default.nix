{ self, ... }:
{
  imports = [
    ./disk.nix
    ../../modules/nixos/core/nix.nix
  ]
  ++ builtins.attrValues self.nixosModules;

  networking.hostName = "shinoa";
  fileSystems."/persist".neededForBoot = true;

  users.groups.hxragi = { };
  users.users.hxragi = {
    isNormalUser = true;
    group = "hxragi";
    extraGroups = [ "wheel" ];
    hashedPasswordFile = "/persist/passwords/hxragi";
  };
  hjem.users.hxragi.enable = true;

  system.stateVersion = "26.11";
}
