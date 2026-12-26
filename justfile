set shell := ["bash", "-euo", "pipefail", "-c"]

default:
    @just --list

fmt:
    nixfmt default.nix host modules wrappers packages
    statix check .
    deadnix --fail .

check:
    nix-build -A shinoa --no-out-link

run pkg:
    nix-build -A wrappers.{{pkg}} --no-out-link | xargs -I{} {}/bin/{{pkg}}

switch:
    nh os switch --file . nixos.shinoa

test:
    nh os test --file . nixos.shinoa

vm:
    nh os build-vm --file . nixos.shinoa

update:
    npins update
    nix-build -A shinoa --no-out-link

update-one name:
    npins update {{name}}
    nix-build -A shinoa --no-out-link

gc:
    nh clean all --keep 5 --keep-since 14d
    sudo nix-store --optimise
    sudo systemd-tmpfiles --create --clean --exclude-prefix=/dev
    df -h / /nix/store
