{ lib, ... }:
let
  maskedTtys = lib.listToAttrs (
    map (n: {
      name = "getty@tty${toString n}";
      value.enable = false;
    }) (lib.range 2 12)
  );
  maskedSerialTtys = lib.listToAttrs (
    map (n: {
      name = "serial-getty@ttyS${toString n}";
      value.enable = false;
    }) (lib.range 0 3)
  );
in
{
  services.acpid.enable = false;

  systemd = {
    services = {
      "NetworkManager-wait-online".enable = false;
    }
    // maskedTtys
    // maskedSerialTtys;

    sockets."systemd-pstore".enable = false;

    user.services = {
      "dbus-org.bluez.obex".enable = false;
      obex.enable = false;
      xdg-document-portal.enable = false;
    };
  };
}
