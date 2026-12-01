{ lib, ... }:
{
  systemd.services = {
    "systemd-coredump@".enable = false;
    "serial-getty@ttyS0".enable = false;
    "serial-getty@ttyS1".enable = false;
  }
  // lib.genAttrs (map (n: "getty@tty${toString n}") (lib.range 2 12)) (_: {
    enable = false;
  });
}
