{
  sops = {
    defaultSopsFile = ../../secrets/secrets.yaml;
    age.keyFile = "/persist/var/lib/sops-nix/key.txt";

    secrets.hxragi-password.neededForUsers = true;
  };
}
