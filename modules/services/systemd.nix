_: {
  services.journald.settings.Journal = {
    Storage = "persistent";
    Compress = true;

    SystemMaxUse = "50M";
    SystemKeepFree = "10G";
    MaxRetentionSec = "1month";

    ForwardToSyslog = false;
  };

  systemd = {
    settings.Manager = {
      DefaultMemoryAccounting = true;
      DefaultTasksAccounting = false;
      DefaultIOAccounting = true;
      DefaultIPAccounting = false;
    };

    units = {
      "dev-ttyS0.device".enable = false;
      "dev-ttyS1.device".enable = false;
      "dev-ttyS2.device".enable = false;
      "dev-ttyS3.device".enable = false;
    };

    services."systemd-coredump@".enable = false;

    sockets = {
      "systemd-coredump".enable = false;
      "systemd-machined".enable = false;
      "systemd-importd".enable = false;
      "systemd-hostnamed".enable = false;
    };

    targets.getty.wants = [ ];
  };
}
