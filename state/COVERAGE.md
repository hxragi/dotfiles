# Mandatory Full-Stack Coverage

## 1. Repository & Nix Engine
- [ ] Nix implementation, build/diff tooling, and code quality toolchain
- [ ] Flake / entry-point architecture & modular directory layout
- [ ] User-space configuration & wrapped-packages strategy
- [ ] Secrets management & declarative state/persistence

## 2. OS Foundation
- [ ] Disk partitioning, filesystem, bootloader, secure boot, initrd
- [ ] Kernel, CPU/I/O schedulers, memory/swap, power management
- [ ] Privilege escalation & core system utilities
- [ ] Networking, Wi-Fi, DNS, firewall, Bluetooth
- [ ] Audio subsystem, media routing, GPU & hardware acceleration
- [ ] System security, sandboxing, service hardening

## 3. Desktop & Session
- [ ] Display protocol, compositor, multi-monitor layout
- [ ] Session/display manager, screen locker, idle daemon
- [ ] Status bar, notification daemon, application launcher, OSD
- [ ] Desktop portals, clipboard, screenshots, screen recording

## 4. Visual System, Ergonomics & Display Calibration
- [ ] Unified theming engine & single-source-of-truth color palette
- [ ] Cross-toolkit visual parity (Wayland native, GTK3/4, Qt5/6, terminal, TUI, editor, browser)
- [ ] Typography stack (monospace, UI sans, serif, emoji/CJK fallbacks, fontconfig hinting/subpixel rendering)
- [ ] Monitor-calibrated sizing (fractional/integer scaling, exact font pt/px sizes, cursor size, UI spacing derived from `state/HARDWARE.md` PPI)
- [ ] Cursor theme & icon theme
- [ ] Wallpaper / lockscreen / greeter visual consistency

## 5. Shell, Editor & Userland
- [ ] Terminal emulator & multiplexer
- [ ] Interactive shell, prompt, completions
- [ ] Primary editor / IDE environment
- [ ] Core CLI replacements (files, search, diff, VCS, monitoring)
- [ ] Essential GUI apps (browser, file manager, media/PDF viewers)
