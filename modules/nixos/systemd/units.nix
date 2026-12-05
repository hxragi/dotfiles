{ lib, ... }:
{
  systemd = {
    units = {
      "dev-ttyS0.device".enable = false;
      "dev-ttyS1.device".enable = false;
      "dev-ttyS2.device".enable = false;
      "dev-ttyS3.device".enable = false;
    };

    services = {
      "systemd-coredump@".enable = false;
      "serial-getty@ttyS0".enable = false;
      "serial-getty@ttyS1".enable = false;
    }
    // lib.genAttrs (map (n: "getty@tty${toString n}") (lib.range 2 12)) (_: {
      enable = false;
    });

    sockets = {
      "systemd-coredump".enable = false;
      "systemd-machined".enable = false;
      "systemd-importd".enable = false;
      "systemd-hostnamed".enable = false;
      "systemd-pstore".enable = false;
    };

    targets.getty.wants = [ ];

    timers."systemd-tmpfiles-clean".enable = true;
  };
}
