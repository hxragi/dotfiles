{
  flake.modules.nixos.ntpd-rs = {
    services = {
      timesyncd.enable = false;
      ntpd-rs.enable = true;
    };
  };
}
