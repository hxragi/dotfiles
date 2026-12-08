{
  flake.modules.homeManager.masked-units =
    { lib, config, ... }:
    let
      units = [
        "dbus-org.bluez.obex.service"
        "obex.service"
        "xdg-document-portal.service"
      ];

      maskedUnit = unit: "systemd/user/${unit}";
      maskUnit = _: { source = config.lib.file.mkOutOfStoreSymlink "/dev/null"; };
    in
    {
      xdg.configFile = lib.genAttrs (map maskedUnit units) maskUnit;
    };
}
