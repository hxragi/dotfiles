# Secrets: agenix (primary).
# Deferred alternative (not wired): sops-nix + betterleaks.
# - agenix: SSH-key age identities, minimal surface, activation-time decryption.
# - sops-nix: YAML/JSON/dotenv/binary multi-recipient secrets + sops CLI workflow.
# Choose one secrets manager; do not enable both.
_: {
  age.identityPaths = [
    # Host identity (persisted across impermanence).
    "/persist/etc/ssh/ssh_host_ed25519_key"
  ];
}
