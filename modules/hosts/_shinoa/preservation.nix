{ user }: { pkgs, ... }: {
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
      pkgs.util-linuxMinimal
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

  systemd.suppressedSystemUnits = [ "systemd-machine-id-commit.service" ];

  preservation = {
    enable = true;

    preserveAt."/persist" = {
      directories = [
        "/var/log"
        {
          directory = "/var/lib/nixos";
          inInitrd = true;
        }
        "/var/lib/systemd/backlight"
        "/var/lib/systemd/rfkill"
        "/var/lib/systemd/timers"
        "/var/lib/bluetooth"
        "/var/lib/tailscale"
        "/var/lib/sops-nix"
      ];

      files = [
        {
          file = "/etc/machine-id";
          inInitrd = true;
        }
      ];

      users.${user} = {
        directories = [
          ".dotfiles"
          ".ssh"
          ".gnupg"
          ".gemini"
          ".config/antigravity"
          ".config/gh"
          ".config/hushmic"
          ".config/net.imput.helium"
          ".config/obsidian"
          ".config/sops"
          ".config/vesktop/sessionData"
          ".local/share/discord-phoenix"
          ".local/share/PrismLauncher/assets"
          ".local/share/PrismLauncher/instances"
          ".local/share/PrismLauncher/libraries"
          ".local/share/Steam"
          ".local/share/battlenet"
          ".local/share/cargo"
          ".local/share/containers/storage"
          ".local/share/direnv"
          ".local/share/fish"
          ".local/share/keyrings"
          ".local/share/materialgram/tdata"
          ".local/share/nvim"
          ".local/share/opencode"
          ".local/share/rustup"
          ".local/share/umu"
          ".local/share/zoxide"
          ".local/state/hushmic"
          ".local/state/nvim/shada"
          ".local/state/opencode"
          ".local/state/wireplumber"
          ".pirn/"
          "documents"
          "downloads"
          "projects"
        ];

        files = [ ".local/share/PrismLauncher/accounts.json" ];
      };
    };
  };
}
