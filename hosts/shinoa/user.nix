{
  config,
  pkgs,
  ...
}:
{
  users = {
    mutableUsers = false;
    manageLingering = false;

    users.hxragi = {
      isNormalUser = true;

      extraGroups = [
        "wheel"
        "podman"
        "audio"
      ];

      shell = pkgs.fish;
      hashedPasswordFile = config.sops.secrets.hxragi-password.path;
    };
  };
}
