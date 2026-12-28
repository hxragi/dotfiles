{ lib, ... }:
{
  services = {
    earlyoom.enable = true;

    resolved.settings.Resolve = {
      LLMNR = false;
      MulticastDNS = false;
    };

    openssh = {
      openFirewall = false;
      settings = {
        PermitRootLogin = "no";
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
      };
    };
  };

  security = {
    auditd.enable = true;
    audit = {
      enable = "lock";
      failureMode = lib.mkDefault "printk";
    };
  };
}
