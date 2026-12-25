_: {
  services = {
    thermald.enable = true;
    tuned = {
      enable = true;
      ppdSupport = true;
    };
  };
}
