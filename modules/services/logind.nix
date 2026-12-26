_: {
  services = {
    acpid.enable = false;
    logind.settings.Login.HandlePowerKey = "ignore";
  };
}
