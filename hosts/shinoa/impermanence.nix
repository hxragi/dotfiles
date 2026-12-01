{
  pkgs,
  user,
  ...
}:
{
  boot.initrd.systemd.services.rollback = {
    description = "Rollback BTRFS @root subvolume to a pristine state";
    wantedBy = [ "initrd.target" ];
    requires = [ "initrd-root-device.target" ];
    after = [ "initrd-root-device.target" ];
    before = [ "sysroot.mount" ];
    unitConfig.DefaultDependencies = "no";
    serviceConfig.Type = "oneshot";
    path = [
      pkgs.btrfs-progs
      pkgs.coreutils
      pkgs.util-linux
    ];
    script = ''
      mkdir -p /btrfs_tmp
      mount -o subvolid=5 /dev/disk/by-partlabel/disk-main-root /btrfs_tmp

      if [[ -e /btrfs_tmp/@root ]]; then
        delete_subvolume_recursively() {
          local subvol="$1"
          local child
          while IFS= read -r child; do
            delete_subvolume_recursively "/btrfs_tmp/$child"
          done < <(btrfs subvolume list -o "$subvol" | cut -f 9- -d ' ')
          btrfs subvolume delete "$subvol"
        }

        delete_subvolume_recursively /btrfs_tmp/@root
      fi

      btrfs subvolume snapshot /btrfs_tmp/@blank /btrfs_tmp/@root
      umount /btrfs_tmp
    '';
  };

  programs.fuse.userAllowOther = true;

  environment.persistence."/persist" = {
    hideMounts = true;

    directories = [
      "/var/log"
      "/var/lib/nixos"
      "/var/lib/systemd/backlight"
      "/var/lib/systemd/coredump"
      "/var/lib/systemd/rfkill"
      "/var/lib/systemd/timers"
      "/var/lib/bluetooth"
      "/var/lib/tailscale"
      "/var/lib/sops-nix"
    ];

    files = [
      "/etc/machine-id"
    ];

    users.${user} = {
      directories = [
        ".dotfiles"
        ".ssh"
        ".gnupg"
        ".gemini"
        ".config/antigravity"
        ".config/equibop"
        ".config/net.imput.helium"
        ".config/sops"
        ".local/share/PrismLauncher"
        ".local/share/Steam"
        ".local/share/battlenet"
        ".local/share/cargo"
        ".local/share/containers"
        ".local/share/direnv"
        ".local/share/fish"
        ".local/share/keyrings"
        ".local/share/materialgram"
        ".local/share/nvim"
        ".local/share/rustup"
        ".local/share/umu"
        ".local/share/zoxide"
        ".local/state/nvim"
        ".local/state/wireplumber"
        "documents"
        "downloads"
        "projects"
      ];
    };
  };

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
