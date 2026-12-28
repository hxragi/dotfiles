# State (Hot Memory)
- **Iteration**: 148 (Hostile Bloat Auditor)
- **Phase**: complete (all PLAN tasks done; awaiting live firmware Secure Boot enrollment & reboot test).

## Last action (iter 148)
- Closure snapshot in prompt was empty; audited `modules/nixos/core/*`, `modules/nixos/network/dns.nix`, and `modules/nixos/desktop/*`.
- Removed orphaned dead module `modules/nixos/desktop/herdr.nix` (not imported in `modules/flake/nixos-modules.nix`; `ARCHITECTURE.md` marks `herdr` optional/disabled by default).

## Active blockers / coverage gaps
- Kernel/scheduler policy undecided (scx/stock verified).
- GPU/HW accel policy undecided (PRIME offload/sync, bus IDs, VAAPI, RTD3).
- Session lock/idle: none selected/enabled for Umbriel/Noctalia.
- Portals UX: no clipboard, screenshot, or screen-recording client tools selected.
- Flatpak sandboxing deferred (AppArmor baseline; no Flatpak/bubblewrap policy).

## Key architectural decisions (resolved)
- **SSoT**: Stylix (static base16 `nocturne-dark`) owns palette/fonts/cursor/icons/sizes.
- **User-space**: Hjem + smfh via `nixosModules.hjem-base`.
- **Desktop**: Umbriel + Noctalia shell + noctalia-greeter (primary). Portals: umbriel+gtk only, wlr off, `xdgOpenUsePortal=true`.
- **Boot/persist/secrets**: disko + lanzaboote + systemd-boot(memtest86) + impermanence + agenix (sops-nix deferred).
- **Terminal/shell/editor**: Ghostty + kmscon; Fish+Starship+Atuin; standalone nixvim.
- **Core CLI/GUI**: eza/ripgrep/fd/bat/fzf/delta/difft/jj/yazi/pay-respects/worktrunk/nix-index; Zen+Luciole+sioyek+qview+mission-center.
- **Privilege**: `security.run0` + run0-sudo-shim; sudo/sudo-rs off; wheel password required.
- **Networking**: NM + iwd, nftables firewall, Bluetooth on (`powerOnBoot` false), DNS via blocky.
- **Audio**: PipeWire + WirePlumber (ALSA+Pulse compat), rtkit, user services `restartIfChanged=false`.
- **Power/thermals**: thermald + power-profiles-daemon + upower (TLP/auto-cpufreq/tuned deferred).
- **Hardening**: earlyoom, resolved LLMNR/mDNS off, auditd + locked non-stalling rules, sshd closed/hardened.
- **Sandboxing**: AppArmor on; Flatpak deferred; bubblewrap consumer-pulled only.

## Counts & Next
- VERIFIED: 105 | LEADS: 232 unchecked / 40 checked | CANDIDATES: 0
- Next: manual Secure Boot Setup Mode enrollment & test reboot (all `state/PLAN.md` tasks complete).

## Recent failure causes (nix gate)
- `nixfmt`, `statix`, `deadnix` missing in harness (`./harness/sensors.sh`); format/lint skipped.
- Early `nix eval` (iters 1–2) failed with Lix `flakes` disabled; resolved via `--extra-experimental-features flakes`.
- Iters 2–4 `nix eval` failed: flake lacked `nixosConfigurations.nixos.config.system.build.toplevel.drvPath` (output/attr mismatch; host is now `shinoa` and evaluates cleanly).
