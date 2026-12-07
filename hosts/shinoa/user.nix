{
  config,
  pkgs,
  user,
  ...
}:
{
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
}
