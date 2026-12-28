# Privilege escalation: stock systemd run0 + sudo-shim (SUID-free).
# sudo/sudo-rs kept disabled; wheel requires password (explicit policy).
_: {
  security = {
    run0 = {
      enable = true;
      wheelNeedsPassword = true;
      "sudo-shim".enable = true;
    };

    sudo.enable = false;
    sudo-rs.enable = false;
  };
}
