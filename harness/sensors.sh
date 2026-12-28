#!/usr/bin/env bash
set -euo pipefail

STATE_DIR="${STATE_DIR:-state}"
HOST="${HOST:-shinoa}"
MAX_STATE_BYTES=5000

dedup_file() {
  local file="$1"
  [[ -f "$file" ]] || return 0
  awk '!seen[$0]++ || /^$/' "$file" > "${file}.tmp" && mv "${file}.tmp" "$file"
}

sensor_dedup() {
  dedup_file "$STATE_DIR/LEADS.md"
  dedup_file "$STATE_DIR/CANDIDATES.md"
  dedup_file "$STATE_DIR/VERIFIED.md"
  dedup_file "$STATE_DIR/REJECTED.md"
}

sensor_hardware_probe() {
  local out="$STATE_DIR/HARDWARE.md"
  [[ -s "$out" ]] && return 0

  {
    echo "# Hardware & Display Ground Truth"
    echo ""
    echo "## Displays (Resolution, Refresh Rate, Physical Size)"
    if command -v niri >/dev/null 2>&1 && niri msg outputs >/dev/null 2>&1; then
      niri msg outputs
    elif command -v wlr-randr >/dev/null 2>&1; then
      wlr-randr
    else
      for edid in /sys/class/drm/card*-*/edid; do
        [[ -s "$edid" ]] || continue
        echo "### $edid"
        if command -v edid-decode >/dev/null 2>&1; then
          edid-decode "$edid" | grep -E 'Maximum image size|Detailed Timing|DTD' | head -n 6
        else
          cat "$(dirname "$edid")/modes" 2>/dev/null | head -n 3
        fi
      done
    fi

    echo ""
    echo "## CPU & GPU"
    if command -v lscpu >/dev/null 2>&1; then
      lscpu | grep -E 'Model name|CPU\(s\):' || true
    else
      grep -m1 'model name' /proc/cpuinfo || true
    fi

    if command -v lspci >/dev/null 2>&1; then
      lspci | grep -iE 'vga|3d|display|network|audio' || true
    else
      nix shell nixpkgs#pciutils -c lspci | grep -iE 'vga|3d|display|network|audio' || true
    fi

    echo ""
    echo "## Memory & Storage"
    free -h || true
    lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS || true
  } > "$out"
}

sensor_candidates_count() {
  grep -cE '^- ' "$STATE_DIR/CANDIDATES.md" 2>/dev/null || true
}

sensor_plan_open() {
  grep -cE '^- \[ \]' "$STATE_DIR/PLAN.md" 2>/dev/null || true
}

sensor_needs_compaction() {
  local size
  size=$(wc -c < "$STATE_DIR/STATE.md")
  (( size > MAX_STATE_BYTES ))
}

sensor_closure_bytes() {
  local out
  out=$(nix --extra-experimental-features 'nix-command flakes' build ".#nixosConfigurations.${HOST}.config.system.build.toplevel" --no-link --print-out-paths 2>/dev/null) || return 1
  nix path-info -S "$out" | awk '{print $2}'
}

sensor_closure_report() {
  nix --extra-experimental-features 'nix-command flakes' build ".#nixosConfigurations.${HOST}.config.system.build.toplevel" --no-link --print-out-paths \
    | xargs -I{} sh -c 'echo "TOTAL: $(nix path-info -Sh "{}" | awk "{print \$2}")"; nix path-info -Sh "{}" | sort -h | tail -n 20'
}
