# Impermanence scaffold: persist only required system state under /persist.
# No broad home persistence. Extend per-service/user only after verification.
_: {
  environment.persistence."/persist" = {
    hideMounts = true;

    directories = [
      # System identity/state required across boots.
      "/var/lib/nixos"
      "/var/log"
      # Secure Boot key material (sbctl/lanzaboote pkiBundle). Enrollment is manual.
      "/var/lib/sbctl"
    ];

    files = [
      # Stable machine identity (required for journal, DHCP, etc.).
      "/etc/machine-id"
      # SSH host identity (referenced by agenix identity path).
      "/etc/ssh/ssh_host_ed25519_key"
      "/etc/ssh/ssh_host_ed25519_key.pub"
    ];

    users.hxragi = {
      directories = [
        ".config/nixos"
        ".ssh"
        ".config/net.imput.helium"
        ".config/opencode"
      ];
    };
  };
}
