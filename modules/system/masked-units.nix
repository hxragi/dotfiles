_: {
  systemd = {
    services."NetworkManager-wait-online".enable = false;
    user.services = {
      "dbus-org.bluez.obex".enable = false;
      obex.enable = false;
      xdg-document-portal.enable = false;
    };
  };
}
