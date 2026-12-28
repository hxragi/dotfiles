# Btrfs root rollback for impermanence (matches hxragi/dotfiles pattern).
# Rolls @root back to a pristine @blank snapshot on every boot via initrd.
{ pkgs, ... }:
{
  boot.initrd.systemd.services.rollback = {
    description = "Rollback BTRFS @root subvolume to a pristine state";
    wantedBy = [ "initrd.target" ];
    requires = [ "initrd-root-device.target" ];
    after = [ "initrd-root-device.target" ];
    before = [ "sysroot.mount" ];
    unitConfig.DefaultDependencies = "no";
    serviceConfig.Type = "oneshot";
    path = builtins.attrValues {
      inherit (pkgs)
        btrfs-progs
        coreutils
        util-linuxMinimal
        ;
    };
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

  systemd.suppressedSystemUnits = [ "systemd-machine-id-commit.service" ];
}
