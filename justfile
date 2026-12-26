set shell := ["bash", "-euo", "pipefail", "-c"]

default:
    @just --list

fmt:
    find default.nix host modules wrappers packages -name "*.nix" ! -path "packages/_sources/*" -print0 | xargs -0 nixfmt
    statix check .
    deadnix --fail --exclude npins/default.nix packages/_sources/generated.nix .

check:
    nix-shell -p nixf-diagnose --run 'find default.nix host modules wrappers packages -name "*.nix" ! -path "packages/_sources/*" -print0 | xargs -0 nixf-diagnose'
    nix-shell -p ast-grep --run '! ast-grep --lang nix --pattern '\''with $A; $B'\'' default.nix host modules wrappers packages | grep -q .'
    nix-shell -p ast-grep --run '! ast-grep --lang nix --pattern '\''rec { $$$ }'\'' default.nix host modules wrappers packages | grep -q .'
    nix-build -A shinoa --no-out-link --option abort-on-warn true --option allow-import-from-derivation false

run pkg:
    nix-build -A wrappers.{{pkg}} --no-out-link | xargs -I{} {}/bin/{{pkg}}

switch: fmt check
    nh os switch --file . nixos.shinoa -- --option abort-on-warn true --option allow-import-from-derivation false

test: fmt check
    nh os test --file . nixos.shinoa -- --option abort-on-warn true --option allow-import-from-derivation false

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
