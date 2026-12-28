set shell := ["bash", "-euo", "pipefail", "-c"]

default:
    @just --list

fmt:
    nix fmt

check:
    nix flake check --print-build-logs

switch:
    nh os switch

home:
    nh home switch

update:
    nix flake update
    nix flake check --print-build-logs

gc:
    nh clean all --keep 5 --keep-since 14d
    sudo nix-store --optimise
    sudo systemd-tmpfiles --create --clean --exclude-prefix=/dev
    df -h / /nix/store

audit:
    systemctl list-units --type=service --state=running --no-pager
    systemctl list-timers --all --no-pager
    systemctl list-sockets --all --no-pager
    systemctl --user list-units --type=service --no-pager

persist-audit:
    @echo "Checking /persist/home/$USER against preservation.nix..."
    @declared=$(sed -n '/users\.\${user}/,/};/p' modules/hosts/_shinoa/preservation.nix | grep -oE '"[^"]+"' | tr -d '"'); \
    base="/persist/home/$USER"; \
    for root in "" ".config"; do \
      dir="$base${root:+/$root}"; \
      [ -d "$dir" ] || continue; \
      for entry in "$dir"/* "$dir"/.*; do \
        [ -e "$entry" ] || continue; \
        name="$(basename "$entry")"; \
        case "$name" in .|..|.config|.local) continue ;; esac; \
        rel="${root:+$root/}$name"; \
        grep -qxF "$rel" <<<"$declared" || grep -q "^${rel}/" <<<"$declared" || echo "$rel"; \
      done; \
    done | sort
