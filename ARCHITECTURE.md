# NixOS Architecture Blueprint (from scratch)

> **Scope**: single-host laptop (`x86_64-linux`) with hybrid Intel/NVIDIA graphics and dual 1080p@144Hz displays.  
> **Rule**: uses **only components already verified in `state/VERIFIED.md`** plus stock NixOS/nixpkgs primitives (marked `BASELINE` when no verified alternative exists). No unverified packages/options are assumed.

## 0. Coverage & Gap Audit (vs `state/COVERAGE.md`)

| Coverage domain | Verified solution(s) | Status |
|---|---|---|
| 1. Nix implementation / build-diff / code quality | `tix`, `statix`, `deadnix`, `nixfmt-tree` (stock nixpkgs); `ndg` | **COVERED** |
| 1. Flake / entry-point / modular layout | `flake-parts` + `nix-systems`; patterns: `mkTarget`/autoload, `firn` tag composition, `mynixos` `mkApp`, dual-channel host metadata + checks, split `pkgsBase`/`pkgsAccel` overlay groups | **COVERED** (patterns adopted locally; no `firn`/`mynixos`/`celesrenata` flake imports) |
| 1. User-space config / wrapped-packages strategy | `Hjem` + `smfh` + XDG/D-Bus/clobber guard; optional `hjem-rum`/`hjem-impure`; Noctalia `extraPackages` wrapper + build-time config validation; `qtengine` dual NixOS/Hjem module pattern | **COVERED** (choose Hjem path) |
| 1. Secrets management & declarative state/persistence | `agenix` (primary) or `sops-nix + betterleaks` (alternative); `impermanence`; Noctalia `key_source="file"`/`credential_source="file"` | **COVERED** |
| 2. Disk partitioning / filesystem / bootloader / secure boot / initrd | `disko` + `lanzaboote` + `systemd-boot` (memtest86) + `sbctl` + `impermanence` (btrfs subvol layout) | **COVERED** (filesystem layout is declarative design; btrfs is observed baseline) |
| 2. Kernel / CPU+I/O schedulers / memory+swap / power management | `zramSwap` (zstd) + swapfile fallback + vm sysctl tuning (stock); high-swappiness zram variant | **PARTIAL GAP**: no verified kernel/scheduler/power-profile/thermals component selected (no SCX/cachyos-kernel/TLP/auto-cpufreq/thermald verified). Use stock kernel + stock power baseline until verified. |
| 2. Privilege escalation & core system utilities | stock `security.run0` + `run0-sudo-shim` (preferred) / `sudo-rs` alternative; `Kanata + Glide` (input utility) | **COVERED** |
| 2. Networking / Wi-Fi / DNS / firewall / Bluetooth | `blocky` (DNS sinkhole/DoH-DoT) + `headscale` (optional mesh) | **PARTIAL GAP**: no verified Wi-Fi backend (NM/iwd), firewall policy tool, or Bluetooth stack component. Use stock NixOS `networking`/`firewall`/`bluetooth` baselines; log leads. |
| 2. Audio subsystem / media routing / GPU & hw accel | `PipeWire` with `restartIfChanged = false` (stock module pattern) | **PARTIAL GAP**: no verified WirePlumber policy, GPU (Intel/NVIDIA/PRIME/VAAPI) or hw-accel component selection. Use stock NixOS PipeWire/NVIDIA/Intel baselines; log leads. |
| 2. System security / sandboxing / service hardening | `nexus-hardening` pattern (wg-only sshd, resolved LLMNR/mDNS off, earlyoom, validated deploy), auditd+sudoers pattern, vicinae input-server wrapper isolation | **PARTIAL GAP**: no verified sandboxing framework (bubblewrap/flatpak/apparmor profile set) selected. Apply stock hardening primitives only. |
| 3. Display protocol / compositor / multi-monitor layout | `Umbriel` (wlroots, color mgmt, VRR, virtual outputs) + monitor-model/EDID assertion pattern | **COVERED** |
| 3. Session/display manager / screen locker / idle daemon | `noctalia-greeter` (preferred) or `greetd+regreet`; constrained `--sync` Polkit appearance sync | **PARTIAL GAP**: no verified screen locker / idle daemon component selected (Noctalia shell has lock surfaces but no dedicated verified lock/idle daemon entry). Log lead. |
| 3. Status bar / notification daemon / launcher / OSD | `Noctalia` v5 (`programs.noctalia`) | **COVERED** |
| 3. Desktop portals / clipboard / screenshots / screen recording | Umbriel + `xdg-desktop-portal-umbriel` (+ portal wiring) | **PARTIAL GAP**: no verified clipboard manager, screenshot, or screen-recording tool selected. Log leads. |
| 4. Unified theming engine & SSoT palette | `Stylix` (primary SSoT) + `base16.nix`/`base16-schemes`; `matugen`/Noctalia templates as runtime alternatives (not SSoT when Stylix selected) | **COVERED** |
| 4. Cross-toolkit visual parity | Stylix targets + `adw-gtk3`/Flatpak flattening + qtct/Base16Kvantum; Noctalia GTK/Qt/KColorScheme templates; `qtengine`/`darkly+plasma-integration`/qtct patterns; GTK4 `prefers-color-scheme`; OSC 4/10/11; `firefox-gnome-theme`; Zen/Chromium templates | **COVERED** |
| 4. Typography stack | `Atkinson Hyperlegible` (UI sans) + `IBM Plex Serif` (serif) + `CommitMono` (mono, primary) / `Paper Mono` (alt) + `Noto Color Emoji` (emoji) + `fontconfig.aliases` typed fallbacks | **COVERED** |
| 4. Monitor-calibrated sizing | Calculated below from `state/HARDWARE.md` (real PPI) | **COVERED (this document)** |
| 4. Cursor & icon theme | `Bibata-Modern-Ice` + `Papirus`/`Papirus-Dark` (luminance-aware recolor hook optional) | **COVERED** |
| 4. Wallpaper / lockscreen / greeter visual consistency | Noctalia wallpaper + noctalia-greeter constrained sync; `awww` optional (only if Noctalia wallpaper insufficient) | **COVERED** |
| 5. Terminal emulator & multiplexer | `Ghostty` (systemd mode) + `kmscon` (VT); `herdr` (optional agent multiplexer) | **COVERED** |
| 5. Interactive shell / prompt / completions | `Fish` + `Starship` + `Atuin` | **COVERED** |
| 5. Primary editor / IDE environment | standalone `nixvim` (`packages.nvim`) | **COVERED** |
| 5. Core CLI replacements | `ripgrep`, `fd`(baseline)/`eza`/`lsd`, `bat`, `fzf`, `delta`, `difftastic`, `jujutsu`, `yazi`, `pay-respects`, `worktrunk`, `nix-index`(+db) | **COVERED** |
| 5. Essential GUI apps | Browser: `Zen Browser` (primary) / `Helium` (alt); File manager: `Luciole` (+`yazi` TUI); PDF: `sioyek`; Image: `qview`; Monitor: `mission-center` | **PARTIAL GAP**: no verified video/media player selected. Log lead. |

**Critical gaps to log/resolve before build (do not guess):** Wi-Fi backend, firewall policy, Bluetooth stack, GPU/PRIME/VAAPI, screen locker/idle daemon, clipboard, screenshots/screen recording, power management/thermals, kernel/scheduler policy, video player.

## 1. Display-Calibrated Ergonomics (from `state/HARDWARE.md`)

### 1.1 Real PPI

| Output | Panel | Native | Phys (mm) | Diagonal | PPI | Dot pitch |
|---|---|---:|---:|---:|---:|---:|
| eDP-1 (AUO 0xAF90) | 14" laptop | 1920x1080 @144.149Hz | 340 x 190 | 389.49 mm (15.334") | **143.66 PPI** | 0.1768 mm |
| DP-1 (Xiaomi Mi Monitor) | 24" external | 1920x1080 @144.106Hz | 530 x 290 | 604.15 mm (23.786") | **92.61 PPI** | 0.2743 mm |

Formula: `PPI = sqrt(Wpx^2 + Hpx^2) / (sqrt(Wmm^2 + Hmm^2) / 25.4)`

### 1.2 Scale & Layout (Wayland logical)

| Output | Scale | Logical size | Logical PPI | Rationale |
|---|---:|---:|---:|---|
| DP-1 | **1.00** (integer) | 1920x1080 | 92.61 | Reference density; crisp 1:1 pixel mapping. |
| eDP-1 | **1.25** (fractional) | 1536x864 | 114.93 | 144.66 PPI physical is too small at 1.0; 1.5 would yield cramped 1280x720. 1.25 balances readability and workspace. |

Layout: `DP-1` at `0,0` (primary, right/external), `eDP-1` at `-1536,0` (left of DP-1, aligned top) when both connected. Single-display fallback: whichever is connected uses its own scale.

VRR: supported on both; keep **disabled by default** (both currently disabled) — enable per-output only after stability verification (Umbriel supports VRR).

### 1.3 Calibrated Size Tokens (SSoT)

All sizes are **logical**. Physical rendering = logical * output scale.

| Token | Value | Physical @ DP-1 (1.0, 92.61 PPI) | Physical @ eDP-1 (1.25, 114.93 logical PPI) | Use |
|---|---:|---:|---:|---|
| `font.ui.size` | **11 pt** | 14.15 px (0.153") | 17.56 px physical / 14.05 px logical | UI sans, bar, launcher, notifications |
| `font.mono.size` | **11 pt** | 14.15 px | 17.56 px physical | Terminal, editor, code blocks |
| `font.serif.size` | **12 pt** | 15.44 px | 19.16 px physical | Documents/reading surfaces |
| `font.terminal.size` | **11 pt** | 14.15 px | 17.56 px physical | Ghostty / kmscon |
| `font.editor.size` | **11 pt** | 14.15 px | 17.56 px physical | Nixvim GUI/terminal |
| `cursor.size` | **24 px** | 24 px (0.259") | 30 px physical | Bibata-Modern-Ice; optional 32 px if preferred on eDP |
| `ui.gap.inner` | **4 px** | 4 px | 5 px physical | Compositor inner gaps |
| `ui.gap.outer` | **8 px** | 8 px | 10 px physical | Compositor outer gaps |
| `ui.border.width` | **2 px** | 2 px | 2-3 px physical | Focused border |
| `ui.radius` | **10 px** | 10 px | 12-13 px physical | Surfaces/cards/notifications |
| `ui.radius.small` | **6 px** | 6 px | 8 px physical | Buttons/inputs |
| `ui.padding` | **8 px** | 8 px | 10 px physical | Standard padding |

Notes:
- pt -> px: `px = pt * PPI / 72`. 11pt chosen as the comfort point: readable on 92.6 PPI 1.0 and not oversized on 114.9 logical PPI.
- Font hinting: `slight`, subpixel `rgb`, lcdfilter `default` (fontconfig baseline). Disable subpixel when output is rotated/non-RGB (not applicable here).
- Integer cursor size avoids fractional-cursor blur; 24 px is the safest cross-output default.


## 2. Single Source of Truth (SSoT) Design System

**Rule:** no hardcoded hex, font name, size, cursor size, radius, or gap outside the SSoT module (`theme/` or `modules/theme.nix`). All consumers read from `config.theme` / Stylix options.

### 2.1 Color Tokens (Base16, dark)

Scheme: `nocturne-dark` (custom, declared in-repo as base16 YAML/attrset; fed to `stylix.base16Scheme`).

| Token | Hex | Role |
|---|---|---|
| `base00` | `#14161B` | Primary background |
| `base01` | `#1C1F27` | Raised background / status bar |
| `base02` | `#2A2F3A` | Selection / surface highlight |
| `base03` | `#5F6778` | Comments / muted / disabled |
| `base04` | `#A6ADBA` | Secondary foreground |
| `base05` | `#D7DCE5` | Default foreground (primary text) |
| `base06` | `#E7EAF0` | Bright foreground |
| `base07` | `#F6F7FA` | Highest contrast foreground |
| `base08` | `#E67E80` | Red / errors / destructive |
| `base09` | `#E39A6A` | Orange / warnings / constants |
| `base0A` | `#D9BF77` | Yellow / notices / classes |
| `base0B` | `#A7C080` | Green / success / strings |
| `base0C` | `#83C092` | Cyan / info / support |
| `base0D` | `#7FBBB3` | Blue / primary accent / functions / links |
| `base0E` | `#D699B6` | Magenta / keywords / special |
| `base0F` | `#C48B76` | Brown / deprecated / muted accent |

Semantic mapping (derived, not duplicated):
- `bg`=`base00`, `bg.alt`=`base01`, `bg.sel`=`base02`
- `fg`=`base05`, `fg.muted`=`base04`, `fg.dim`=`base03`
- `accent`=`base0D`, `accent.alt`=`base0E`
- `ok`=`base0B`, `warn`=`base0A`, `err`=`base08`, `info`=`base0C`
- `border.focus`=`base0D`, `border.normal`=`base02`
- `urgency.low`=`base0C`, `urgency.normal`=`base0D`, `urgency.critical`=`base08`

Polarity: **dark** (`stylix.polarity = "dark"`).

### 2.2 Typography (SSoT)

| Role | Family | Package (nixpkgs) | Size | Weight/Style |
|---|---|---|---:|---|
| UI sans | **Atkinson Hyperlegible** (v1, verified) | `pkgs.atkinson-hyperlegible` | 11 pt | Regular/Medium/Bold |
| Monospace (primary) | **Commit Mono** | `pkgs.commit-mono` | 11 pt | Regular/Bold/Italic |
| Monospace (alt/fallback) | **Paper Mono** | `pkgs.paper-mono` | 11 pt | Regular |
| Serif | **IBM Plex Serif** | `pkgs.ibm-plex` (select families) | 12 pt | Regular/Italic/Bold |
| Emoji | **Noto Color Emoji** | `pkgs.noto-fonts-color-emoji` | — | Regular |
| Symbols fallback | (none extra; avoid unverified Nerd Fonts) | — | — | — |

Fontconfig (stock NixOS module): `fonts.fontconfig.defaultFonts` + typed `fonts.fontconfig.aliases.<family>` for deterministic fallback chains. Rendering: hinting `slight`, antialias on, subpixel `rgb`, lcdfilter `default`.

> Note: `atkinson-hyperlegible-next` exists in nixpkgs but the verified entry is for `atkinson-hyperlegible` (0-unstable-2021-04-29). Either is acceptable if re-verified at build time; default to verified v1.

### 2.3 Icons, Cursor, Wallpaper

| Role | Value | Package |
|---|---|---|
| Icon theme (dark) | **Papirus-Dark** | `pkgs.papirus-icon-theme` |
| Icon theme (light fallback) | **Papirus** | `pkgs.papirus-icon-theme` |
| Cursor theme | **Bibata-Modern-Ice** | `pkgs.bibata-cursors` |
| Cursor size | **24 px** | — |
| Wallpaper | declarative image asset in repo (`assets/wallpaper.*`) managed by Stylix/Noctalia | — |

### 2.4 Shape, Motion, Opacity

| Token | Value |
|---|---:|
| `radius` | 10 px |
| `radius.small` | 6 px |
| `border.width` | 2 px |
| `gap.inner` | 4 px |
| `gap.outer` | 8 px |
| `padding` | 8 px |
| `opacity.terminal` | 0.97 |
| `opacity.popups` | 0.95 |
| `opacity.desktop` | 1.0 |
| `animation` | enabled, subtle (compositor default/short); respect reduced-motion where supported |

### 2.5 SSoT Wiring (zero hardcoded duplicates)

| Consumer | Source of truth | Mechanism |
|---|---|---|
| Compositor (Umbriel) | `config.theme.*` / Stylix | generated Umbriel config/colors from Nix module |
| Bar/launcher/notifications/OSD (Noctalia) | Stylix -> Noctalia HM target | `modules/noctalia/hm.nix` maps `colors.withHashtag`, fonts, opacity, wallpaper |
| Greeter (noctalia-greeter) | Stylix/Noctalia + constrained `--sync` | declarative base + Polkit-scoped appearance sync |
| GTK3/GTK4 | Stylix GTK module + Noctalia GTK templates (runtime) | **choose one owner**: Stylix for static declarative; Noctalia GTK templates for runtime. Default: Stylix (static SSoT). Do not let both mutate same files. |
| Qt5/Qt6 | Stylix qtct/Base16Kvantum OR `qtengine` | **choose one**: `qtengine` (single JSON, live reload, KDE scheme) preferred for modernity; fallback qtct. Both verified. |
| Terminal (Ghostty) | Stylix Ghostty target / generated config | colors/font/opacity from SSoT |
| Terminal (kmscon) | Stylix kmscon module | font/palette from SSoT |
| Editor (Nixvim) | Nixvim colorscheme module reading palette | base16 palette passed as Nix values |
| Firefox/Zen | `firefox-gnome-theme` (package) + Stylix/userChrome wiring | theme files declaratively linked; no manual hex |
| Chromium/Helium | Noctalia/Chromium `BrowserThemeColor` policy template pattern | declarative tmpfiles/policy from palette |
| CLI tools (bat/eza/delta/yazi/btop) | Stylix targets or generated configs | from same palette/fonts |
| Cursor/icons | Stylix cursor/icons options | `Bibata-Modern-Ice` / `Papirus-Dark` |


## 3. Full NixOS Blueprint

### 3.1 Flake & Repo Layout

Flake inputs (minimal, follow `nixpkgs` where possible):
- `nixpkgs` (NixOS unstable small/stable per policy; default unstable for desktop freshness)
- `flake-parts` (`hercules-ci/flake-parts`, follows `nixpkgs-lib`)
- `systems` (`nix-systems/default`)
- `disko` (`nix-community/disko`, follows `nixpkgs`)
- `impermanence` (`nix-community/impermanence`)
- `lanzaboote` (`nix-community/lanzaboote`, follows `nixpkgs`) — secure boot
- `stylix` (`nix-community/stylix`, follows `nixpkgs`) — SSoT theming
- `agenix` (`ryantm/agenix`, follows `nixpkgs`) — secrets
- `hjem` (`feel-co/hjem`, follows `nixpkgs`) — user-space file/link manager
- `hjem-rum` (optional, follows `hjem`/`nixpkgs`) — app modules
- `noctalia` (`noctalia-dev/noctalia`, follows `nixpkgs`) — shell/greeter integration module (use `cachix` branch only when pinning policy accepts)
- `noctalia-plugins` (`github:noctalia-dev/official-plugins`, `flake = false`) — declarative plugin source
- `umbriel` (optional flake only if tracking beyond nixpkgs; prefer stock `pkgs.umbriel`)
- `zen-browser` (`0xc000022070/zen-browser-flake`, follows `nixpkgs`/`home-manager` input not required if using package only)
- `helium` (`cjavad/nixpille-helium`, follows `nixpkgs`)
- `qtengine` (optional, `kossLAN/qtengine`) — only if selected over qtct

No-import policy: do **not** import `firn`, `mynixos`, `vogix`, `celesrenata/nix-flakes`, `LeeKrane/nixos-dotfiles` as flake inputs; adopt only verified patterns.

Directory layout (pattern: `mkApp`/autoload-style local modules + flake-parts):

```text
flake.nix
flake.lock
ARCHITECTURE.md
state/
assets/wallpaper.*
hosts/
  <host>/
    default.nix          # host metadata + imports
    hardware.nix         # generated hardware facts (no secrets)
    disk.nix             # disko layout
modules/
  flake/                 # flake-parts modules (checks, packages, overlays)
  nixos/
    core/                # nix settings, locale, users, sudo/run0, shells
    boot/                # disko+lanzaboote+impermanence+systemd-boot
    hardware/            # gpu, audio, bluetooth, power, input
    network/             # wifi, firewall, dns, tailscale/headscale client
    security/            # auditd, hardening, secrets
    desktop/             # umrbiel/noctalia/greeter/portals
  hjem/
    profiles/            # per-user profile
    apps/                # app configs (ghostty, fish, nvim pkg, git, etc.)
  theme/                 # SSoT tokens + stylix wiring + bridge
  lib/                   # local helpers (mkApp/autoload-like, overlayGroups)
packages/                # local wrappers/packages (only when needed)
overlays/                # named overlayGroups (common/desktop/dev)
checks/                  # eval assertions (host metadata, no hardcoded hex drift)
```

### 3.2 Build / Diff / Quality Toolchain

- Nix implementation: **Lix/Nix compatible flake workflow** (repo uses standard flake commands; no unverified daemon replacement).
- Diff: `nvd` or `nix store diff-closures` (stock tooling) — baseline.
- Format/lint: `nixfmt-tree` (formatter), `statix` (lint), `deadnix` (dead code) — stock nixpkgs.
- Type/check: `tix` (stock nixpkgs first) for Nix static analysis/LSP.
- Docs: `ndg` (stock nixpkgs) if module docs needed.
- Secret scan: `betterleaks` (stock nixpkgs) in pre-commit/check.
- Checks (flake): host metadata assertions, `no-flake-nixconfig` pattern, `nix fmt -- --check`/statix/deadnix, lua syntax check for generated lua (if any), user-option rename propagation check (pattern).

### 3.3 Boot / Disk / Persistence / Secure Boot

- Partitioning: `disko` declarative layout.
- Filesystem: **btrfs** subvolumes (observed in hardware) with `compress=zstd`, `noatime` (baseline options to confirm). Subvols: `@root`, `@nix`, `@persist`, `@log`, `@home` (or project-specific) — exact layout finalized in disk.nix.
- Impermanence: `impermanence` NixOS module; persist only required state (`/persist`): machine-id, ssh host keys, NetworkManager/iwd state (when selected), tailscale, sops/age identities, user allowlisted dirs. No broad home persistence.
- Bootloader: `systemd-boot` (stock) with `memtest86` entry enabled.
- Secure Boot: `lanzaboote` (`boot.lanzaboote.enable = true`, `boot.loader.systemd-boot.enable = lib.mkForce false` per lanzaboote docs pattern) + `sbctl` for key management. Persist PKI bundle when impermanent.
- Initrd: systemd initrd (stock NixOS default path) unless hardware requires otherwise.
- Kernel: stock `linuxPackages_latest`/default unless verified kernel selected later (**GAP: no verified kernel/scheduler**).

### 3.4 Networking / DNS / Security / Privilege

- DNS/adblocking: `blocky` (`services.blocky`) with DoH/DoT upstreams, build-time config validation, hardened systemd unit. Local resolver pointed at blocky.
- Wi-Fi: **GAP** (no verified backend). Baseline candidate: stock NixOS networking module; select iwd/NetworkManager after verification.
- Firewall: **GAP** (no verified policy beyond stock). Baseline: `networking.firewall.enable = true` (stock) with minimal opens.
- Bluetooth: **GAP**. Baseline stock `hardware.bluetooth` only after verification.
- Mesh/VPN (optional): `headscale` self-hosted pattern only for server role; client uses stock tailscale if/when verified (not selected now).
- Privilege escalation: **stock `security.run0.enable = true` + `security.run0.sudo-shim.enable = true`**; keep `security.sudo.enable = false` and `security.sudo-rs.enable = false`. `wheelNeedsPassword` as policy decision.
- Hardening (cherry-picked, workstation-safe): LLMNR/mDNS off via `services.resolved.settings.Resolve` (if resolved used), `earlyoom`, auditd locked rules (non-stalling pattern), pinned-flake sudoers alternative not needed with run0 shim, no `allowNoPasswordLogin`, no nonlocal bind unless required.
- Sandboxing: **GAP** (no verified framework). Do not claim bubblewrap/flatpak/apparmor profile coverage.

### 3.5 Audio / GPU / Power

- Audio: stock `services.pipewire` (`pipewire`, `pipewire-pulse`, `wireplumber` enable) with **`restartIfChanged = false`** on user services (verified pattern) and `enableDefaultPath = false` for overridden units.
- GPU/accel: **GAP** (no verified Intel/NVIDIA/PRIME/VAAPI selection). Hardware facts: Intel Raptor Lake-P UHD + NVIDIA GA107BM RTX 3050 6GB. Must verify PRIME/offload, VAAPI, NVIDIA open/kernel module policy before build.
- Power/thermals: **GAP**. Baseline: stock power-management; verify `power-profiles-daemon`/`thermald`/`auto-cpufreq`/TLP conflicts before selection.
- Swap/memory: `zramSwap.enable = true` (stock defaults: zstd, 50%, priority 5) + optional disk swapfile fallback; sysctl: `vm.page-cluster=0`, `vm.watermark_boost_factor=0`, `vm.watermark_scale_factor=125`, dirty bytes caps (verified pattern).

### 3.6 Desktop / Session

- Compositor: **Umbriel** (stock `pkgs.umbriel` preferred; flake only if needed). `programs.umbriel.enable = true`, portal via `xdg-desktop-portal-umbriel`.
- Shell/Bar/Launcher/Notifications/OSD: **Noctalia** (`programs.noctalia` / `services.noctalia` as per chosen module). Use HM or Hjem module provided by Noctalia; package from stock or flake `cachix` branch per trust/cache policy. Settings validated by build-time `config validate`.
- Greeter: **noctalia-greeter** (stock module `services.displayManager.noctalia-greeter`) for visual/ecosystem parity. Alternative: `greetd+regreet` (also verified).
- Lock/idle: **GAP** (no verified locker/idle daemon). Noctalia provides lock surfaces; idle daemon must be verified before wiring.
- Portals: `xdg.portal` with Umbriel portal; add GTK portal only if required by specific apps (minimize).
- Clipboard/screenshots/screen recording: **GAP** — no verified selection.

### 3.7 Apps / Shell / Editor / CLI

- Terminal: **Ghostty** (systemd mode, `programs.ghostty.systemd.enable = true` when HM used; otherwise user service) primary; **kmscon** for VT.
- Multiplexer: **herdr** optional (agent panes) — only if workflow needs it; otherwise none.
- Shell: **Fish** + `Starship` + `Atuin` (daemon off unless sync explicitly configured). Keep Bash available for POSIX scripts.
- Editor: **standalone nixvim** package (`packages.${system}.nvim`) with base16 theme from SSoT; no HM/NixOS coupling required.
- CLI replacements (stock nixpkgs): `ripgrep` (+HM `programs.ripgrep.arguments` when HM used), `fd`, `bat`, `fzf`, `eza` (or `lsd`, pick one), `delta`, `difftastic`, `jujutsu`, `yazi` (`yy` wrapper), `pay-respects`, `worktrunk`, `nix-index` (+ nix-index-database optional), `wl-gammarelay-rs` only if Noctalia night light insufficient.
- GUI apps: `Zen Browser` (primary, flake package/module), `Helium` (optional alt), `Luciole` (file manager), `sioyek` (PDF), `qview` (images), `mission-center` (system monitor). Video player **GAP**.


## 4. Conflict Resolutions

| Conflict | Decision | Rationale |
|---|---|---|
| **Stylix vs Noctalia runtime theming vs matugen** (SSoT) | **Stylix is declarative SSoT**. Noctalia consumes Stylix palette via verified Stylix Noctalia HM target; Noctalia runtime template engine disabled/limited to avoid file ownership fights. Matugen kept as optional runtime generator only if Stylix is later dropped. | "Single source of truth" + "zero hardcoded duplicates" requires one owner. |
| **Stylix (no Hjem module) vs Hjem (verified user-space)** | Use **Stylix NixOS module** for system targets (bootloader/kmscon/regreet/fonts/gtk/qt where supported) + **Hjem** for dotfiles/packages/services. Bridge remaining user targets by generating configs from `config.lib.stylix.colors` in local Nix modules (same source). Do not introduce HM unless a required Stylix target is HM-only and cannot be bridged. | Preserves minimal footprint and Hjem modernity; avoids mixed HM+Hjem unless necessary. |
| **Noctalia GTK templates vs Stylix GTK module** | **Stylix owns GTK** when static SSoT selected. Noctalia GTK apply/undo hooks not enabled (they mutate files and conflict with declarative symlinks). | File ownership must be single. |
| **qtct/Base16Kvantum vs qtengine vs plasma-integration/darkly** | Prefer **qtengine** (single JSON, live reload, Qt5+Qt6, verified) if flake input accepted; else **Stylix qtct** (zero extra input). Do not run darkly+plasma-integration simultaneously with qtengine. | qtengine gives modern live parity with one config; qtct is lowest-risk fallback. |
| **noctalia-greeter vs greetd+regreet** | **noctalia-greeter** primary (ecosystem/visual parity, zero Qt/GTK). Keep regreet as fallback. | One greeter enabled. |
| **Umbriel flake module vs nixpkgs module** | **Stock nixpkgs `programs.umbriel`** by default. Flake only for pre-release tracking. | Fewer inputs, Hydra binaries, avoids module collision. |
| **awww vs Noctalia wallpaper** | **Noctalia wallpaper management** primary. `awww` only if needed for animated wallpaper outside Noctalia control. | Avoid redundant daemon. |
| **eza vs lsd** | **eza** primary (native `theme.yml`, verified template pattern). | One `ls` replacement. |
| **Ghostty vs rio** | **Ghostty** primary (verified, systemd mode, mature). `rio` not selected. | Avoid two terminal stacks. |
| **herdr multiplexer** | Optional; disabled by default. | Minimal footprint. |
| **agenix vs sops-nix** | **agenix** primary (SSH host-key age identities, minimal). `sops-nix` alternative if YAML/multi-recipient workflow needed. | One secrets system. |
| **run0-sudo-shim vs sudo-rs** | **stock `security.run0` + sudo-shim** primary. `sudo-rs` only if run0 incompatibility found. | SUID-free, stock module. |
| **Blocky vs resolved/mDNS defaults** | `blocky` as DNS policy layer; resolved may remain as stub only if required, with LLMNR/mDNS off. | Avoid dual DNS authority. |

## 5. Non-negotiables / Validation

- Every option/package/file before build: verify in local `nixpkgs` / flake eval / upstream source (Rule 4).
- No hardcoded color/font/size outside SSoT module.
- No HM+Hjem duplication of the same file.
- No extra flake input without verified need; set `inputs.nixpkgs.follows = "nixpkgs"` everywhere.
- `nix fmt`, `statix`, `deadnix`, `betterleaks`, `tix` (where practical), and flake checks pass before switching.
- Secure boot keys backed up and persisted; impermanence restore tested.

