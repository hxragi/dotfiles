{ user, ... }:
{
  services.btrfs.autoScrub = {
    enable = true;
    interval = "monthly";
    fileSystems = [ "/" ];
  };

  systemd.tmpfiles.rules = [
    "d /persist/swap 0700 root root -"
    "h /persist/swap - - - - +C"
    "d /persist/torrents 0755 ${user} users -"
    "h /persist/torrents - - - - +C"
    "d /persist/steam/shadercache 0755 ${user} users -"
    "h /persist/steam/shadercache - - - - +C"
    "d /persist/steam/compatdata 0755 ${user} users -"
    "h /persist/steam/compatdata - - - - +C"
    "d /persist/vms 0755 ${user} users -"
    "h /persist/vms - - - - +C"
  ];
}
