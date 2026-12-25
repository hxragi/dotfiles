{ user, ... }:
{
  services.btrfs.autoScrub = {
    enable = true;
    interval = "monthly";
    fileSystems = [ "/" ];
  };

  systemd.tmpfiles.settings."10-persist" = {
    "/persist/swap" = {
      d = {
        user = "root";
        group = "root";
        mode = "0700";
      };
      h.argument = "+C";
    };
    "/persist/torrents" = {
      d = {
        inherit user;
        group = "users";
        mode = "0755";
      };
      h.argument = "+C";
    };
    "/persist/steam/shadercache" = {
      d = {
        inherit user;
        group = "users";
        mode = "0755";
      };
      h.argument = "+C";
    };
    "/persist/steam/compatdata" = {
      d = {
        inherit user;
        group = "users";
        mode = "0755";
      };
      h.argument = "+C";
    };
    "/persist/vms" = {
      d = {
        inherit user;
        group = "users";
        mode = "0755";
      };
      h.argument = "+C";
    };
  };
}
