{ user, ... }:
{
  sops = {
    defaultSopsFile = ../../secrets/secrets.yaml;
    age.keyFile = "/persist/var/lib/sops-nix/key.txt";

    secrets."${user}-password".neededForUsers = true;
  };
}
