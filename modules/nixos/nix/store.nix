{
  nix = {
    settings = {
      auto-optimise-store = true;
      keep-derivations = false;
      keep-outputs = false;
    };

    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
  };
}
