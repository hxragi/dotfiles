- **[Display protocol, compositor, multi-monitor layout] `niri (via sodiboo/niri-flake) + uwsm + xwayland-satellite`**
  - **Source**: `github:sodiboo/niri-flake` (rev `9ee3e13b60643448228353097880521658b2fe0e`, `lastModified: 2026-08-04 15:28:25 UTC`)
  - **Rejection reason**: Flake wrapper is stale (~5 months behind), pinned to older versions than stock `nixpkgs-unstable`, and fails against current `nixpkgs-unstable` due to a removed dependency. Note: this rejects the **`sodiboo/niri-flake` wrapper**, not `niri`/`uwsm`/`xwayland-satellite` from stock `nixpkgs`.
  - **Concrete proof (Lix 2.95.4, `x86_64-linux`)**:
    - `sodiboo/niri-flake` versions: `niri-stable` = `25.08`, `niri-unstable` = `unstable-2026-08-02-feb3e43`, `xwayland-satellite-stable` = `0.7`, `xwayland-satellite-unstable` = `0.8.2`, `nixpkgs-stable` locked to `nixos-25.11`.
    - Local `nixpkgs` (`nixpkgs-unstable`) versions are strictly newer: `niri` = `26.04`, `uwsm` = `0.27.3`, `xwayland-satellite` = `0.8.3`.
    - `flake.nix:107` hard-asserts `assert libdisplay-info_0_2.version == "0.2.0";`, while local `nixpkgs#libdisplay-info` is `0.4.0` and `nixpkgs#libdisplay-info_0_2` fails evaluation with ``error: `libdisplay-info_0_2` has been removed as it is was unused in Nixpkgs.``
    - README explicitly notes `home-manager` is not an input and HM configurations are not automatically tested by CI.
    - Stock `nixpkgs` already includes `nixos/modules/programs/wayland/niri.nix` (maintainers: `getchoo`, `sodiboo`; handles `restartIfChanged = false`, `enableDefaultPath = false`, `xdg.portal.config.niri`, `useNautilus`) and `nixos/modules/programs/wayland/uwsm.nix`.

- **[Cross-toolkit visual parity] `catppuccin-gtk` (polarity-matched override alongside Stylix)**
  - **Source**: `https://github.com/catppuccin/gtk` / `nixpkgs#catppuccin-gtk` (`1.0.3`, `GPL-3.0-or-later`)
  - **Rejection reason**: Upstream repository `catppuccin/gtk` was **officially archived on 2024-06-02** (read-only, unmaintained). Local `nixpkgs#catppuccin-gtk` is frozen at `1.0.3` and already carries downstream compatibility patches (`./fix-inconsistent-theme-name.patch`, `./python-3.14.patch`). Disabling `stylix.targets.gtk.enable` to lock into hardcoded Catppuccin variants (`latte`/`frappe`/`macchiato`/`mocha`) also breaks single-source-of-truth parity with dynamic palettes (Stylix / Noctalia).

- **[Primary editor / IDE environment] `Helix + Steel plugins (vim.hx, steel-pty, forest.hx, notify.hx, glyph.hx, microscope.hx)`**
  - **Source**: `https://github.com/not-matthias/dotfiles-nix/blob/main/flake.nix` / `nixpkgs#helix` (`25.07.1`, `MPL-2.0`)
  - **Rejection reason**: Upstream Helix's Steel Scheme plugin system (PR `#8675`, `steel-event-system` branch) **remains unmerged into mainline Helix** as of late 2026. Stock `nixpkgs#helix` (`25.07.1`) has no Steel support; running these plugins requires maintaining an out-of-tree fork (`steel-event-system` / `steelix`) compiled from source with ongoing upstream rebase/API-churn hacks. (Note: this rejects the unmerged **Steel plugin fork stack**, not stock `nixpkgs#helix` itself.)

- **[Essential GUI apps] `nix-webapps` (`TLATER/nix-webapps`)**
  - **Source**: `github:TLATER/nix-webapps` (rev `1bb9ee8e3f428575c1c6898ae7af8d96416d696a`, `lastModified: 2024-12-21 21:14:58 UTC`)
  - **Rejection reason**: **Stale 2+ years** with unmodified template metadata (`description = "Description for the project"`), pins `nixpkgs` from `2024-12-17` (`d3c42f18...`), `flake-parts` from `2024-12`, and `systems` from `2023`. Pulls 4 flake inputs (`flake-parts`, `nixpkgs`, `systems`, `pkgs-by-name-for-flake-parts`) solely to wrap a 47-line `mkChromiumApp` derivation (`imports/lib.nix`) using `makeShellWrapper` + `makeDesktopItem` with aging hardcoded Chromium flags (`UseOzonePlatform`, `--ozone-platform-hint=auto`). Trivially replaceable with a local helper against stock `nixpkgs` if ever needed.

- **[Nix implementation, build/diff tooling, and code quality toolchain] `Determinate Nix (telemetry/auto-GC opted out)` (`DeterminateSystems/determinate`)**
  - **Source**: `https://flakehub.com/f/DeterminateSystems/determinate/*` / `github:DeterminateSystems/determinate` (rev `0708f5aebb7de7751ac1b4af184a103d086bf3d0`, `lastModified: 2026-12-23 21:20:10 UTC`, `determinate-nixd` `v3.26.0`)
  - **Rejection reason**: Poor fit for a clean, minimal personal NixOS setup compared to **Lix `2.95.4`** (already running on this host with zero telemetry and zero commercial daemon lock-in). Concrete issues verified in `flake.nix` and `modules/nixos.nix`:
    - Pulls prebuilt external `determinate-nixd` binaries from `https://install.determinate.systems/determinate-nixd/tag/v3.26.0/...` and redirects `nix.registry.nixpkgs` to FlakeHub's `nixpkgs-weekly/0.1`.
    - Enables usage telemetry (IDS) and Sentry crash reporting by default, requiring out-of-band opt-outs (`DETSYS_IDS_TELEMETRY=disabled`, `NIX_SENTRY_ENDPOINT=""` or `telemetry.sentry.endpoint: null`).
    - `modules/nixos.nix` exposes only `determinate.enable` and `determinate.edgeCacheSubstituters` (no telemetry or auto-GC opt-out options), and directly owns `environment.etc."determinate/config.json"` when `edgeCacheSubstituters` is set, colliding with manual opt-out JSON config.

- **[Status bar, notification daemon, application launcher, OSD] `Dank Material Shell` (`programs.dank-material-shell`)**
  - **Source**: `https://github.com/nix-community/stylix/blob/master/modules/dank-material-shell/hm.nix`
  - **Rejection reason**: **Renamed/superseded upstream and absent from stock `nixpkgs`**. Stylix's `modules/dank-material-shell/hm.nix` silently becomes a no-op when `programs.dank-material-shell` is missing and writes identical `dark = theme; light = theme;` JSON.
    - `nix eval nixpkgs#dank-material-shell` -> `error: flake 'flake:nixpkgs' does not provide attribute 'dank-material-shell'`.
    - `nix eval nixpkgs#dms-shell` -> `warning: 'dms-shell' has been renamed to 'dux-shell'` (`dux-shell-2.2.0`, `MIT`, `https://github.com/duxlabs-dev/dux-shell.git`, tag `v2.2.0`, `broken = false`, `mainProgram = "dms"`).
    - Stock `nixpkgs` already provides `nixos/modules/programs/wayland/dux-shell.nix` (`programs.dux-shell`, bundling `dux-qt-runtime`, `matugen`, `cava`, and `qtmultimedia`). Evaluate `dux-shell` directly if a Qt/Go shell alternative to `noctalia` is ever needed.

- **[Unified theming engine & single-source-of-truth color palette] `Base16 YAML variant auto-detection` (`firn` regex hack)**
  - **Source**: `github:tompassarelli/firn` (`modules/styling/default.nix`, rev `49b4a3b68a5c49f6c88fbed932f002d83c8cdda8`, `2026-12-26`)
  - **Rejection reason**: Brittle regex scraping paired with eval-time derivation reading (`IFD`).
    - Reads `${pkgs.base16-schemes}/share/themes/${chosenTheme}.yaml` via `builtins.readFile` at eval time (requires realizing `base16-schemes` during evaluation — IFD).
    - Parses YAML with `builtins.match ".*variant: \"([^\"]+)\".*" variantLine`, which silently falls back to `"dark"` on unquoted (`variant: light`), single-quoted (`variant: 'light'`), indented, or omitted `variant:` lines.
    - Redundant with already-verified `stylix` + `base16.nix` structured scheme parsing.

- **[Unified theming engine & single-source-of-truth color palette] `vogix` (`i-am-logger/vogix`)**
  - **Source**: `github:i-am-logger/vogix` (rev `4a8fc91fd9ae1bae581af6ffdd85fa4af9553c3c`, `lastModified: 2026-12-03 01:24:03 UTC`, alpha)
  - **Rejection reason**: Heavy, non-free (`CC BY-NC-SA 4.0`), Hyprland-coupled alpha monorepo with forked inputs and untrusted `nixConfig` — strictly worse fit than already-verified MIT `stylix` + MIT/Apache-2.0 `noctalia`.
    - **Restricted license**: `CC BY-NC-SA 4.0` (NonCommercial, ShareAlike); `flake.nix:69-72` requires consumers to whitelist 7 unfree package names (`vogix`, `vogix-pinentry`, `vogix-accounts`, `vogix-desktop-qml`, `vogix-auth-qml`, `vogix-sddm-theme`, `vogix-plymouth`).
    - **Incomplete alpha**: README explicitly marks `"vogix is alpha"` and leaves Typography, Transparency, Window chrome, Animations, Cursors, Icons, GTK/Qt (`#148`), and HiDPI unchecked; desktop shell, screen shader, and window actions target Hyprland only.
    - **Bloated/forked dependency graph**: 16 locked flake nodes (8 direct: `nixpkgs`, `home-manager`, `devenv`, `rust-overlay`, plus author forks `tinted-schemes`, `iTerm2-Color-Schemes`, `liquidctl/feat/kraken-2024-elite-rgb`, and `vogix16-themes`) and embeds untrusted `nixConfig.extra-substituters = https://devenv.cachix.org`.

- **[Status bar, notification daemon, application launcher, OSD] `Vogix Flight Deck HUD (Quickshell)`**
  - **Source**: `github:i-am-logger/vogix` (`docs/desktop.md`, `flake.nix`, rev `4a8fc91fd9ae1bae581af6ffdd85fa4af9553c3c`)
  - **Rejection reason**: Bundled exclusively inside the already-rejected `vogix` monorepo (`CC BY-NC-SA 4.0`, unfree whitelist `vogix-desktop-qml` + `vogix`, 16-node forked flake graph, untrusted `devenv.cachix.org`).
  - **Concrete proof**:
    - Explicitly **Hyprland-only** (`docs/desktop.md`: `"vogix ships a desktop shell for Hyprland"`; hardcodes Hyprland workspace/window/layout/screencast IPC and `desktop-hyprland` VM check).
    - Tightly coupled to the `vogix` CLI (`vogix desktop reload`/`check`) and `vogix` input engine (`current-mode`, `input-locks.json`).
    - Strictly worse fit than already-verified MIT/Apache-2.0 `noctalia` (`5.8.0`, zero Qt/GTK deps, compositor-agnostic) or building directly on stock `nixpkgs#quickshell` (`0.3.2`).

- **[Privilege escalation & core system utilities] `vogix ontology-driven evdev→uinput input engine`**
  - **Source**: `github:i-am-logger/vogix` (`docs/architecture.md` §7, `flake.nix`, rev `4a8fc91fd9ae1bae581af6ffdd85fa4af9553c3c`)
  - **Rejection reason**: Bundled exclusively inside the already-rejected `vogix` monorepo (`CC BY-NC-SA 4.0`, unfree `vogix` package, 16-node forked flake graph), incomplete, and compositor-coupled — strictly worse fit than already-verified stock `nixpkgs#kanata` (`1.12.0`, `LGPL-3.0-only`).
    - Pulls author's external `github:i-am-logger/pr4xis` Cargo workspace dependency (noted in `flake.nix:94-97` as requiring standard `buildRustPackage` vendoring because `crate2nix` broke on `version.workspace = true`).
    - Couples to Hyprland IPC / active-window event stream and writes `current-mode` / `input-locks.json` for `vogix-desktop`.
    - `docs/architecture.md` explicitly notes multi-key prefixes are unimplemented: `"Future work — multi-key prefixes. No multi-key-prefix machinery ships today."` (even the `emacs` paradigm has no `C-x` prefix).

- **[Unified theming engine & single-source-of-truth color palette] `vogix machine surfaces (VT palette, OpenRGB, liquidctl)`**
  - **Source**: `github:i-am-logger/vogix` (`nix/modules/nixos.nix`, `nix/modules/machine.nix`, rev `4a8fc91fd9ae1bae581af6ffdd85fa4af9553c3c`)
  - **Rejection reason**: Bundled exclusively inside the already-rejected `vogix` monorepo (`CC BY-NC-SA 4.0` unfree whitelist, 16-node forked flake graph including author fork `github:i-am-logger/liquidctl` ref `feat/kraken-2024-elite-rgb`).
    - `nix/modules/nixos.nix` and `nix/modules/machine.nix` couple root `vogix-machine.service` and `vogix-openrgb.service` directly to `config.home-manager.users.<owner>.programs.vogix` and `/var/lib/vogix/machine/palette.json`.
    - Over-scoped hardware assumptions (Kraken Elite, Keychron, DRAM RGB, OpenRGB); VT console theming is already cleanly covered by verified stock `nixpkgs#kmscon` (`10.1.3`).

- **[Unified theming engine & single-source-of-truth color palette] `vogix-design-system` (16-role semantic palette)**
  - **Source**: `github:i-am-logger/vogix-design-system` (rev `618ae85ad751f58ceb0144d619647ee3478d5493`, `2026-11-29`)
  - **Rejection reason**: Restrictive non-free license (`CC BY-NC-SA 4.0`) with no usable Nix module or palette compiler — strictly worse fit than already-verified MIT `stylix` + `base16.nix` or `noctalia` JSON palettes.
    - `README.md:105-106` and `LICENSE` declare `Attribution-NonCommercial-ShareAlike 4.0 International` (`CC BY-NC-SA 4.0`).
    - `flake.nix` (11 lines) exports only `themes = ./.;` (34 directories, zero NixOS/HM/Hjem modules, zero build-time palette generator). Consuming it requires either importing the rejected `vogix` monorepo or re-implementing its Oklab 21-level scale engine.

- **[Terminal emulator & multiplexer] `baud` terminal (`baud-terminal/baud`)**
  - **Source**: `github:baud-terminal/baud` (rev `e90ccc76706f72787a587f5c0fc225806bffdb50`, `lastModified: 2026-11-29 17:53:41 UTC`)
  - **Rejection reason**: Absent from stock `nixpkgs`, unfree/non-commercial license, nightly Rust requirement, and experimental Linux support — strictly worse fit than verified stock `nixpkgs#ghostty` (`1.4.0`, `MIT`).
    - `nix eval nixpkgs#baud` -> `error: flake 'flake:nixpkgs' does not provide attribute 'packages.x86_64-linux.baud', 'legacyPackages.x86_64-linux.baud' or 'baud'`.
    - `flake.nix:193` declares `license = lib.licenses.cc-by-nc-sa-40;` (NonCommercial, ShareAlike; requires explicit `allowUnfreePredicate` whitelisting).
    - `flake.nix:81-83` pins nightly Rust (`pkgs.rust-bin.nightly."2026-11-06".minimal` via `oxalica/rust-overlay`) because `baud-domain` and `baud-font` use `#![feature]` / `cargo-features`, forcing a separate pinned `nixpkgs` (`2026-10-24`) and full local compilation.
    - `flake.nix:55-56` explicitly notes Linux is unverified for daily use: `"Linux, where it has run only on headless Wayland compositors"`.

- **[Wallpaper / lockscreen / greeter visual consistency] `hypr-vogix` screen overlay**
  - **Source**: `github:i-am-logger/hypr-vogix` (rev `4bcbb95186432d76bf8d701c83f9ddec3e7c4710`, `lastModified: 2026-04-08 01:22:17 UTC`)
  - **Rejection reason**: Absent from stock `nixpkgs`, stale ~8.5 months, non-free license (`CC BY-NC-SA 4.0`), Hyprland-only, and part of the already-rejected `vogix` ecosystem.
    - `nix eval nixpkgs#hypr-vogix` -> `error: flake 'flake:nixpkgs' does not provide attribute 'packages.x86_64-linux.hypr-vogix', 'legacyPackages.x86_64-linux.hypr-vogix' or 'hypr-vogix'`.
    - Last modified `2026-04-08 01:22:17 UTC`; `flake.lock` pins `nixpkgs` from `2026-03-16 07:26:50 UTC` (`5b2c2d84341b2afb5647081c1386a80d7a8d8605`).
    - `flake.nix:27,48` declares `license = lib.licenses.cc-by-nc-sa-40;` requiring unfree allowlisting, and ships no NixOS/HM module.

- **[Core CLI replacements] GPU-scoped `btop` override (`rocmSupport`/`cudaSupport`)**
  - **Source**: `github:i-am-logger/mynixos` (`my/users/apps/system-info/btop/default.nix`, rev `cd82f9196c8bca0fd79c70576a3949279c910bc7`, `2026-12-04`)
  - **Rejection reason**: **False premise against current `nixpkgs` (`btop-1.4.8`)** — the override solves a non-existent problem.
  - **Concrete proof (local `nixpkgs/pkgs/by-name/bt/btop/package.nix`, `btop-1.4.8`, `Apache-2.0`, `broken = false`)**:
    - Candidate claims *"The upstream default pulls CUDA unconditionally -- unfree, large, and monitoring nothing on a non-NVIDIA GPU."*
    - Reality in stock `nixpkgs`: defaults are `cudaSupport ? config.cudaSupport` and `rocmSupport ? config.rocmSupport` — **neither is enabled unconditionally**.
    - Even when `cudaSupport = true`, `btop` only adds `autoAddDriverRunpath` to `nativeBuildInputs` (no heavy/unfree CUDA toolkit closure; it loads the driver dynamically).
    - Use stock `nixpkgs#btop` directly; it already follows `config.cudaSupport` and `config.rocmSupport`.

- **[Cursor theme & icon theme] `dux-icons` dynamic palette-rebuilt icon theme**
  - **Source**: `github:noctalia-dev/community-templates/tree/main/dux-icons-color` / `github:duxlabs-dev/dux-icons` (`pushed_at: 2026-12-22T15:25:32Z`)
  - **Rejection reason**: Absent from stock `nixpkgs`, no upstream `flake.nix`, and ambiguous license (`NOASSERTION`). Not worth maintaining a custom Go icon-rebuilder derivation over verified stock `nixpkgs#papirus-icon-theme` (`20260801`) + `nixpkgs#papirus-folders` (`1.14.0`).
    - `nix eval --no-write-lock-file nixpkgs#dux-icons` -> `error: flake 'flake:nixpkgs' does not provide attribute 'packages.x86_64-linux.dux-icons', 'legacyPackages.x86_64-linux.dux-icons' or 'dux-icons'`.
    - `github:duxlabs-dev/dux-icons` (`go.mod`, `Makefile`, `LICENSE`, `NOTICE`) has HTTP `404` for `flake.nix` on `main` and `HEAD`, and GitHub API reports license `spdx_id: "NOASSERTION"`.
    - `dux-icons-color/apply.sh` hard-exits (`exit 1`) unless `dux-icons` is manually built/installed in `PATH`.

- **[Networking, Wi-Fi, DNS, firewall, Bluetooth] BlueZ `Experimental` + auto-pairing `bt-agent` systemd unit**
  - **Source**: `github:LeeKrane/nixos-dotfiles` (`modules/nixos/desktop/bluetooth.nix`, HEAD `132025954e6ab75d2f569826a017217595445eeb`) / `nixpkgs#bluez-tools` (`0-unstable-2020-10-24`)
  - **Rejection reason**: Relies on **6-year-stale, unmaintained `bluez-tools`** and introduces an insecure always-on auto-pairing daemon.
    - `nixpkgs#bluez-tools` points to `khvzak/bluez-tools` commit `f65321736475429316f07ee94ec0deac8e46ec4a` (`2020-10-24`, identical to current upstream `HEAD`).
    - Running `bt-agent --capability=NoInputNoOutput` as a `bindsTo`/`partOf` `bluetooth.service` unit with `Restart = "always"` auto-accepts unauthenticated "Just Works" pairing requests from any nearby Bluetooth device whenever Bluetooth is active.
    - Note: `hardware.bluetooth.settings.General.Experimental = true` alone (for battery reporting on stock `nixpkgs#bluez` `5.87`) is valid and can be enabled without `bt-agent`; handle pairing interactively via the desktop shell's D-Bus agent.

- **[Wallpaper / lockscreen / greeter visual consistency] `plymouth-lone` custom Plymouth theme + silent boot params**
  - **Source**: `github:LeeKrane/nixos-dotfiles` (`pkgs/plymouth-lone/default.nix`, `modules/nixos/desktop/boot.nix`, HEAD `132025954e6ab75d2f569826a017217595445eeb`)
  - **Rejection reason**: Custom vendored package duplicating an existing stock `nixpkgs` package with no upstream flake/release hygiene.
    - `nix eval --no-write-lock-file --json nixpkgs#plymouth-lone` -> `error: flake 'flake:nixpkgs' does not provide attribute 'packages.x86_64-linux.plymouth-lone', 'legacyPackages.x86_64-linux.plymouth-lone' or 'plymouth-lone'`.
    - `pkgs/plymouth-lone/default.nix` is a vendored `stdenvNoCC.mkDerivation` copying Aditya Shakya's `lone` theme with a manual `substituteInPlace` rewrite for hardcoded `/usr/share/plymouth/themes/lone`, while stock `nixpkgs#adi1090x-plymouth-themes` (`1.0`, `GPL-3.0`, `broken = false`) already ships these themes.
    - Silent boot params (`quiet`, `splash`, `udev.log_level=3`, `rd.systemd.show_status=auto`, `consoleLogLevel = 0`) are standard stock NixOS baseline options, and `greetd` + `tuigreet` (`0.11.2`) overlaps with already-verified graphical `greetd + regreet`.

- **[Cross-toolkit visual parity] `qtengine` & `hyprqt6engine` (bundled candidate)**
  - **Source**: `github:kossLAN/qtengine` / `github:hyprwm/hyprqt6engine` / `nixpkgs#qtengine` (`0.2.4`, `BSD-2-Clause`, `broken = false`)
  - **Rejection reason**: Imprecise duplicate bundle of two different tools that are already queued as more specific candidates later in `CANDIDATES.md` (qtengine module/details, hyprqt6engine details). Split verification: `nixpkgs#qtengine` is real (`0.2.4`, matches upstream tag `0.2.4`, `BSD-2-Clause`, `mainProgram = "qtengine"`, not broken) but `hyprqt6engine` is **not in nixpkgs** (`nix eval nixpkgs#hyprqt6engine` / `nixpkgs#qt6Packages.hyprqt6engine` -> attribute missing; `nix search nixpkgs hyprqt` no results) and upstream has no flake (only tag `v0.1.0`, `hyprwm/hyprqt6engine`). Bundled claim cannot be accepted as one clean, nixpkgs-available pick.

- **[Desktop portals, clipboard, screenshots, screen recording] Bidirectional Wayland clipboard sync (`wl-paste --watch` + `socat`)**
  - **Source**: `github:celesrenata/nix-flakes` (`esnixi/clipboard-sync.nix`)
  - **Rejection reason**: Bespoke personal script/config, not a reusable upstream package or module.
    - Inspected `esnixi/clipboard-sync.nix`: it references local repo files (`./clipboard-sync-wayland`, `./clipboard-sync-recv-wayland`) and hardcodes a peer IP (`192.168.42.201`), port (`24802`), and user-specific assumptions.
    - The only reusable insight (Wayland `wl-paste --watch` needs `PartOf=graphical-session.target` + `ConditionEnvironment=WAYLAND_DISPLAY` + env-wrapper against env-import races) is already captured by the verified input-leap EIS/Wayland systemd guard pattern.
    - Underlying tools (`wl-clipboard`, `socat`) are stock `nixpkgs`; no new component to adopt.

- **[Unified theming engine & single-source-of-truth color palette] `kde-material-you-colors` (non-Plasma Qt/KDE theming)**
  - **Source**: `nixpkgs#kde-material-you-colors` / KDE Store `p/2136963` (`python3.14-kde-material-you-colors-2.3.0`)
  - **Rejection reason**: KDE-Plasma-oriented and redundant with already-verified theming sources for this stack.
    - `nix eval --no-write-lock-file --json nixpkgs#kde-material-you-colors` -> `python3.14-kde-material-you-colors-2.3.0`, `GPL-3.0-only`, `broken = false`, `mainProgram = "kde-material-you-colors"`, description `"Automatic color scheme generator from your wallpaper for KDE Plasma powered by Material You"`.
    - The package is real, but its stated target is KDE Plasma wallpaper/scheme generation; for a non-Plasma Wayland compositor stack this overlaps with already-verified `matugen` (Material You + templates) and `stylix`/Noctalia theming paths without a clear non-Plasma superiority proof.

- **[Unified theming engine & single-source-of-truth color palette] Wallpaper-driven OpenRGB gradient daemon (`openrgb-python`)**
  - **Source**: `github:celesrenata/nix-flakes` (`home/system/rgb-gradient.nix`) + stock `nixpkgs#openrgb` / `nixpkgs#python3Packages.openrgb-python`
  - **Rejection reason**: Candidate is a bespoke personal daemon script, not an upstream package/module; underlying libraries are already stock `nixpkgs`.
    - `nixpkgs#openrgb` -> `openrgb-1.1`, `GPL-2.0-or-later`, `broken = false`.
    - `nixpkgs#python3Packages.openrgb-python` -> `python3.14-openrgb-python-0.3.8`, `GPL-3.0-only`, `broken = false`.
    - The candidate's value claim is the personal "wallpaper-driven gradient daemon" glue (repo-specific script/service), which is hardware/palette-path specific and not a reusable upstream component; adopt only the stock `openrgb`/SDK packages if RGB control is later needed.

- **[Secrets management & declarative state/persistence] Pre-`nix-daemon` SOPS GitHub `access-tokens` systemd unit**
  - **Source**: `github:celesrenata/nix-flakes` (`configuration.nix`, `set-github-token` service)
  - **Rejection reason**: Real personal snippet, but brittle/incomplete and inferior to the declarative `sops-nix` pattern.
    - Inspected `https://raw.githubusercontent.com/celesrenata/nix-flakes/main/configuration.nix`: service runs `ExecStart = ''/bin/sh -c 'echo "access-tokens = github.com=$(cat ${config.sops.secrets.github_token.path})" > /etc/nix/access-tokens' ''` before `nix-daemon.service`, but has no `Type=oneshot` / `RemainsAfterExit`, no explicit secret-file permission hardening, uses `/bin/sh`/`cat` instead of Nix store paths, and mutates `/etc/nix/access-tokens` imperatively.
    - The snippet never wires Nix to read that file (`nix.extraOptions = "!include ..."` / access-token setting), so as shown it does not prove end-to-end correctness.
    - Stock/verified alternative is declarative: render a `sops.templates` file and include it via Nix config (`!include ${config.sops.templates.<name>.path}`) or another sops-nix-supported mechanism, avoiding bespoke mutable `/etc` writes and ordering hacks.

- **[Cross-toolkit visual parity] `hyprqt6engine` minimal Qt6 platform theme (`hyprwm/hyprqt6engine`)**
  - **Source**: `github:hyprwm/hyprqt6engine` (`v0.1.0`, `BSD-3-Clause`, `https://wiki.hypr.land/Hypr-Ecosystem/hyprqt6engine/`)
  - **Rejection reason**: Real but inferior/rougher than already-verified `qtengine` and not packaged in `nixpkgs`.
    - `nix eval --no-write-lock-file --json nixpkgs#hyprqt6engine.version` and `nixpkgs#qt6Packages.hyprqt6engine.version` -> attribute missing; `nix search --no-write-lock-file nixpkgs '^hyprqt'` -> no results.
    - Upstream repo (cloned `main`, `VERSION=0.1.0`, BSD-3): CMake requires Qt6 >= 6.9 + `hyprlang`/`hyprutils`; optional KF6Config/ColorScheme/IconThemes. Code confirms `theme:*`/`misc:*` config, KDE `.colors` + qt6ct-style INI palette support, `QPalette::Accent` fallback, and `eventFilter` reapplying `KDE_COLOR_SCHEME_PATH`.
    - Caveats/limits confirmed: Qt6-only (no Qt5), no live reload watcher, no NixOS/HM/Hjem module; `nix/default.nix` builds only against `hyprlang`/`hyprutils`/`qt6Packages.qtbase` and omits optional KF6 buildInputs. Prefer verified `nixpkgs#qtengine` (`0.2.4`, dual Qt5/Qt6, live reload, NixOS+Hjem modules).

- **[Unified theming engine & single-source-of-truth color palette] `vogix-design-system` v1.0.0-unstable.6 Oklab 21-level scales & motion spec**
  - **Source**: `github:i-am-logger/vogix-design-system` (`docs/design-system.md`, rev/HEAD inspected `main`, spec version `1.0.0-unstable.6`)
  - **Rejection reason**: Real spec content, but non-adoptable for this config: non-free license and no usable Nix package/module/compiler (same upstream already rejected as a whole).
    - `docs/design-system.md` exists (version `1.0.0-unstable.6`) describing 16-slot roles, Oklab 21-level scales (`-10..+10`), polarity/background-sunken rule, and motion spec as claimed.
    - `README.md` / `LICENSE` declare `CC BY-NC-SA 4.0` (Attribution-NonCommercial-ShareAlike). `flake.nix` exports only `themes = ./.;` (no NixOS/HM/Hjem module, no palette compiler/package). Not in `nixpkgs`.

- **[Unified theming engine & single-source-of-truth color palette] `vogix-design-system` WCAG/JND conformance engine & `base16` lightness-ruler importer**
  - **Source**: `github:i-am-logger/vogix-design-system` (`docs/conformance/vectors.json`, `scripts/vogix.py`, `scripts/check-sources.sh`)
  - **Rejection reason**: Real scripts/vectors, but same non-free/rejected upstream artifact with no Nix packaging/integration.
    - Repo contains `docs/conformance/vectors.json`, `scripts/vogix.py`, `scripts/generate-examples.py`, and source-manifest checks as claimed.
    - Same `CC BY-NC-SA 4.0` license and `flake.nix` exports only `themes = ./.;`; no `nixpkgs` package/module. Adopting would mean vendoring/reimplementing from a non-free source rather than using an adoptable component.

- **[Nix implementation, build/diff tooling, and code quality toolchain] Parallel `devenv` check tasks + SHA-256 `MANIFEST.toml` source pinning**
  - **Source**: `github:i-am-logger/vogix-design-system` (`devenv.nix`, `scripts/check-sources.sh`, `docs/research/sources/MANIFEST.toml`)
  - **Rejection reason**: Repo-specific development-workflow pattern, not a NixOS stack component; adds `devenv` task/shell dependency where plain Nix checks suffice.
    - `devenv.nix` defines 6 independent tasks (`test:fmt`, `test:sources`, `test:reference`, `test:themes`, `test:previews`, `test:examples`) and forces `devenv:treefmt:run` / `devenv:git-hooks:run` empty before checks.
    - `scripts/check-sources.sh` validates `MANIFEST.toml` and SHA-256 pinned source files/citations. Useful locally for that repo, but not an adoptable NixOS config component and depends on `devenv`/shell workflow; equivalent checks for this config can be modeled as plain `nix flake check`/`runCommand`/`treefmt` without extra framework dependency. Evidence source is CC BY-NC-SA 4.0.

- **[System security, sandboxing, service hardening] `addrwatch` dual-stack ARP/NDP monitor + hardened network-defense stack**
  - **Source**: `github:fln/addrwatch` (`v1.0.2`, `GPL-3.0`, `https://github.com/fln/addrwatch`) + `mynixos` hardened network-defense pattern
  - **Rejection reason**: Not an adoptable, minimal NixOS component in our source set, and the bundled stack is over-scoped/personal.
    - `nix eval --no-write-lock-file --json nixpkgs#addrwatch` -> missing attribute; `nix search --no-write-lock-file nixpkgs '^addrwatch$'` returned no results (not in local `nixpkgs`). No clean flake input.
    - Upstream is real (modular C daemon, ARP/ND/DAD monitoring, stdout/syslog/sqlite3/mysql outputs; releases up to `v1.0.2`) but this is a niche monitor, not a stock-baseline replacement with clear workstation value.
    - The bundled "hardened network-defense stack" mixes unrelated personal services/patterns (`ip monitor link neigh`, rotating `tcpdump`, `suricata` EVE JSON, `zeek` JSON logs, `p0f`, daily `aide-check`, `softflowd`+`ntopng`, automatic `impermanence` persistence) — heavy, high-maintenance, and not a minimal single component; also assumes undeclared persistence/ops choices.

- **[Wallpaper / lockscreen / greeter visual consistency] Wuffs v0.4 + `libjxl` + `libwebp` wallpaper decode pipeline**
  - **Source**: `github:noctalia-dev/noctalia-greeter` (`src/render/core/image_decoder.cpp`)
  - **Rejection reason**: Internal implementation detail, not a standalone selectable NixOS component/module/flake input.
    - The cited decode pipeline lives inside `noctalia-greeter` source (vendored Wuffs + `libjxl`/`libwebp` wiring); adopting it separately is not actionable.
    - Stock `nixpkgs#noctalia-greeter` is already packaged (`noctalia-greeter-1.7.3`, `MIT`, `broken = false`, `mainProgram = "noctalia-greeter-session"`). Decoder/library choices belong to that package build, not to this config's component selection.

- **[Display protocol, compositor, multi-monitor layout] EDID stable output identity matching + buffer-snapped Cairo/Pango text**
  - **Source**: `github:noctalia-dev/noctalia-greeter` (`src/config/output_identity.c`)
  - **Rejection reason**: Internal implementation detail of `noctalia-greeter`, not an independently adoptable NixOS component.
    - Output identity normalization + fractional-scale/Cairo-Pango rendering behavior is baked into the greeter's C codebase; there is no separate package/module/option to select in NixOS.
    - Evaluating the greeter as a component is separate from cherry-picking its internal rendering heuristics; this entry provides no standalone artifact to verify/adopt.

- **[System security, sandboxing, service hardening] Privilege-separated `--sync` helper (`O_NOFOLLOW` + `flock` + Polkit XML check)**
  - **Source**: `github:noctalia-dev/noctalia-greeter` (`src/tools/secure_appearance_sync.cpp`)
  - **Rejection reason**: Internal security implementation detail of `noctalia-greeter`, not a standalone NixOS component to add.
    - The `--sync` helper's `O_NOFOLLOW`/`flock`/`libxml2` Polkit XML checks are part of the greeter source/binary, not a separately packaged service/module.
    - Stock `nixpkgs` already ships `noctalia-greeter-1.7.3` and a `services.displayManager.noctalia-greeter` module that wires the constrained `org.noctalia.greeter.sync-appearance` Polkit rule; no extra standalone component is needed.

- **[Session/display manager, screen locker, idle daemon] `noctalia-greeter` `disabledModules` flake NixOS module**
  - **Source**: `github:noctalia-dev/noctalia-greeter` (`flake.nix`, `nix/nixos-module.nix`) vs stock `nixpkgs` `nixos/modules/services/display-managers/noctalia-greeter.nix`
  - **Rejection reason**: Real flake module, but not superior to the stock `nixpkgs` module for this nixpkgs-based config; it adds flake-input/API divergence.
    - Stock `nixpkgs` already provides `noctalia-greeter-1.7.3` (`MIT`, `broken = false`) and `services.displayManager.noctalia-greeter` (settings->`greeter.toml` tmpfiles, user/group/passwordless-sync assertions, cursor theme mapping, `greetd`/`accounts-daemon`/polkit defaults, constrained Polkit rule) with zero extra flake input.
    - Upstream flake module (`disabledModules` override, `mkRenamedOptionModule`, `greeter-args`/`passwordless-sync-users` option names, `env XDG_DATA_DIRS=...` command shape, settings accepts TOML string/path) is an alternative packaging surface, not a proven technical upgrade over stock; adopting it would add an extra flake input and module-option divergence without a required capability gap.

- **[Unified theming engine & single-source-of-truth color palette] `matugen-parser` (Chumsky typed color template engine)**
  - **Source**: Candidate cited `https://github.com/InioX/matugen/tree/main/matugen-parser` (claimed dedicated Rust 2024 workspace crate)
  - **Rejection reason**: Not a standalone selectable NixOS component/package; internal matugen implementation detail, and the claimed standalone crate is not present in the verified release source.
    - `nix search --no-write-lock-file nixpkgs '^matugen-parser$'` -> no results.
    - Inspected `nixpkgs#matugen` `4.2.0` source (`v4.2.0` tarball): `Cargo.toml` depends on `chumsky = 0.10.0` and contains no `[workspace]`/`matugen-parser` member; no `matugen-parser/` directory exists in the source tree. Template parsing/rendering lives inside `matugen` (`src/template.rs` etc.), not as a separate packaged component.

- **[Unified theming engine & single-source-of-truth color palette] matugen `scheme-smart` & HCT auto-mode detection**
  - **Source**: `github:InioX/matugen` (`src/smart_scheme.rs`, v4.2.0)
  - **Rejection reason**: Built-in feature of `matugen`, not a standalone NixOS component/package/flake input to select separately.
    - Verified in `matugen` v4.2.0 source: `src/smart_scheme.rs` implements `get_smart_opts()` (128x128 thumbnail, colorfulness thresholds `6/20/70` => `SchemeMonochrome/Neutral/TonalSpot/Vibrant`, 1x1 Lanczos3 HCT tone `>60.0` => Light else Dark) with unit tests; `src/main.rs` wires `SchemesEnum::Smart` / `SchemeTypes::SchemeSmart`.
    - Adopt/evaluate as part of verified `nixpkgs#matugen`/`github:InioX/matugen`, not as a separate candidate.

- **[Unified theming engine & single-source-of-truth color palette] matugen dual Material You + base16 generator (`wal` backend)**
  - **Source**: `github:InioX/matugen` (`src/color/base16.rs`, v4.2.0)
  - **Rejection reason**: Built-in feature of `matugen`, not a standalone NixOS component/package/flake input.
    - Verified in `matugen` v4.2.0 source: `src/color/base16.rs` defines `Backend::Wal` (`WalBackend`) and generates base16 (`base00`-`base0F`) gray ramp + hue-dragged accents from image palette or source color; `src/color/color.rs`/template code also exposes `closest_color`/`colors_to_compare` support.
    - No separate `nixpkgs` package/flake/module exists for "matugen wal/base16 backend"; it ships inside `matugen`.

- **[Cross-toolkit visual parity] `matugen-themes` cross-toolkit template catalog (60+ apps + 3 websites)**
  - **Source**: `github:InioX/matugen-themes` (`https://github.com/InioX/matugen-themes`)
  - **Rejection reason**: Template catalog only; not a packaged NixOS component and not available as a clean nixpkgs package or flake module. Adoption would require manual vendoring/copying of templates and app-specific hook wiring.
    - `nix search --no-write-lock-file nixpkgs 'matugen-themes'` -> no results.
    - `git ls-remote https://github.com/InioX/matugen-themes.git HEAD` -> `81dbb64821cd1716371a7590bfab245c0af0d19a` (repo exists), but repo has no nixpkgs package and README instructions are manual (`copy template`, edit `userContent.css`/absolute paths, per-app `output_path` wiring).
    - Useful as reference/templates only; does not meet "clean flake input / packaged component" selection bar by itself.

- **[Cursor theme & icon theme] `papirus-folders` + Matugen `{{ closest_color }}` dynamic folder matching**
  - **Source**: `github:PapirusDevelopmentTeam/papirus-folders` (`v1.14.0`, `MIT`, `https://github.com/PapirusDevelopmentTeam/papirus-folders/archive/v1.14.0.tar.gz`) + matugen-themes template recipe (`https://github.com/InioX/matugen-themes/blob/main/templates/papirus-color`)
  - **Rejection reason**: Mixed real package + brittle matugen-themes recipe; the recipe is not a clean declarative component and its claimed mechanism is partly mis-scoped.
    - `nixpkgs#papirus-folders` is real (`1.14.0`, `MIT`, `broken = false`, `mainProgram = "papirus-folders"`), but has no NixOS/HM declarative module and mutates user icon-theme state (`papirus-folders -u`).
    - Cited template `templates/papirus-color` contains only `current={{colors.primary.default.hex_stripped}}`; the actual "dynamic matching" comes from matugen built-in `colors_to_compare`/`compare_to`/`closest_color` (confirmed in `matugen` v4.2.0 `src/color/color.rs:get_closest_color` + `src/template.rs`), i.e. a matugen feature + template-catalog recipe, not a standalone component.
    - Matugen-themes README recipe requires a sudoers NOPASSWD drop-in for `papirus-folders` and a fire-and-forget `post_hook = 'nohup sudo -n papirus-folders -C {{ closest_color }} -u > /dev/null 2>&1 &'` (privilege-escalation/brittle runtime side effect), manual copy-paste config.

- **[Cross-toolkit visual parity] Live OSC 4/10/11/12/13/17/19/708 terminal sequences with `auto_lightness`**
  - **Source**: `github:InioX/matugen-themes` template (`https://github.com/InioX/matugen-themes/blob/main/templates/terminal-sequences`)
  - **Rejection reason**: Matugen-themes template snippet (manual copy-paste), not a packaged component/module; relies on brittle runtime PTY writes.
    - Template emits raw OSC escapes to an output file (colors 0-15/232/256/257, 10/11/12/13/17/19/708) using `{{ ... | auto_lightness: ... }}`; `auto_lightness` is a built-in matugen filter (not standalone). No nixpkgs package/flake module.
    - Practical application requires pushing sequences to live terminals (commonly `/dev/pts/[0-9]*`), which is a brittle runtime hack (permission/race/only affects already-open PTYs, not declarative terminal config). Template-catalog pattern.

- **[Cross-toolkit visual parity] Wine classic-theme Registry color sync (`wine.reg`)**
  - **Source**: `github:InioX/matugen-themes` template (`https://github.com/InioX/matugen-themes/blob/main/templates/wine.reg`)
  - **Rejection reason**: Niche matugen-themes template snippet with brittle per-prefix imperative application; not a packaged component.
    - Template generates a Windows `.reg` setting `HKCU\Control Panel\Colors`/classic-theme keys from matugen RGB values; no nixpkgs package/flake module.
    - Requires manual `wine regedit` application per `WINEPREFIX` (imperative, prefix-stateful, runtime Wine dependency) and only affects Wine's classic theme path — not a clean declarative NixOS/HM integration.

- **[Cross-toolkit visual parity] GTK4 live reload via `dconf` `color-scheme` flip (`gtk-themes-reload.sh`)**
  - **Source**: `github:InioX/matugen-themes` hook script (`https://github.com/InioX/matugen-themes/blob/main/post-hook-scripts/gtk-themes-reload.sh`)
  - **Rejection reason**: Ad-hoc hook script snippet (not a package/module) with environment-specific assumptions.
    - Script is 11 lines toggling `/org/gnome/desktop/interface/color-scheme` between `prefer-dark`/`prefer-light` via `dconf read/write`; no nixpkgs package/flake module.
    - Brittle runtime workaround: assumes `dconf` + GNOME interface schema are present/writable, causes a visible mode flip, and is only a reload hack for GTK4/libadwaita consumers — not a declarative or compositor-agnostic mechanism.

- **[Typography stack] Variable UI font stack (Google Sans Flex + Space Grotesk + Readex Pro) with dconf axis syntax**
  - **Source**: `github:musabase/end4-hyprland-nixos` (`end4.nix`, personal dotfiles recipe)
  - **Rejection reason**: Bespoke personal font-fetch recipe; key fonts are absent from stock `nixpkgs` and are pulled via brittle raw-GitHub-URL `fetchurl` pins, not a clean packaged component.
    - `nix eval nixpkgs#google-sans-flex` -> missing attribute; `nix eval nixpkgs#space-grotesk` -> missing attribute; `nix eval nixpkgs#readex-pro` -> missing attribute (nixpkgs has `readexpro` `1.2`, `OFL-1.1`, but not the candidate's bundled form).
    - `end4.nix` builds `end4-fonts` via `pkgs.runCommand` + `pkgs.fetchurl` to raw GitHub commit URLs (`end-4/google-sans-flex@251aa5a...`, `google/fonts@7085eb8...` for SpaceGrotesk/ReadexPro) — manual hash maintenance, no upstream Nix package/module/flake output.
    - dconf/Pango axis syntax (`font-name = "Google Sans Flex Medium 11 @opsz=11,wght=500"`) is GNOME/dconf-specific configuration, not a standalone adoptable component; stock-available companion fonts (`material-symbols` `4.0.0-unstable-2026-10-23`, `rubik` `2.200`, `twemoji-color-font` `15.1.0`, `noto-fonts-cjk-sans` `2.004`) do not validate the bundled recipe.

- **[Flake / entry-point architecture & modular directory layout] Atomic dual-pin upstream sync CI (`bump_end4.py` + stub `nix eval`)**
  - **Source**: `github:musabase/end4-hyprland-nixos` (`scripts/bump_end4.py`, fetched 2026-12-27)
  - **Rejection reason**: Bespoke personal-repo maintenance script, not a reusable NixOS component/module/package/flake input.
    - Fetched `scripts/bump_end4.py` (real, 120-line Python script): it only resolves End-4 `main` HEAD + matching `quickshell` `_commit` from upstream PKGBUILD, regex-rewrites `flake.nix`/`end4-home.nix` pins, and writes a PR summary. It does **not** perform the claimed `nix eval --raw` stub-host verification itself (that is workflow responsibility, not this script/component).
    - Tightly coupled to `end4-hyprland-nixos` file layout/markers (`dotsRev = ...`, quickshell URL line) and End-4's Arch PKGBUILD format; no general applicability to this greenfield config.
    - Repo metadata: `github:musabase/end4-hyprland-nixos` exists (`archived=false`) but the artifact is a one-off CI glue script, not an adoptable stack component.

- **[User-space configuration & wrapped-packages strategy] Nix `python3.withPackages` `.venv/bin/activate` shim**
  - **Source**: `github:musabase/end4-hyprland-nixos` (`end4-home.nix`, fetched 2026-12-27)
  - **Rejection reason**: Bespoke personal HM shim, not a reusable upstream component/module.
    - Fetched `end4-home.nix`: writes `~/.local/state/quickshell/.venv/bin/activate` as a 4-line stub exporting `VIRTUAL_ENV`/`PATH` to a `pkgs.python3.withPackages` closure and defining `deactivate() { :; }`.
    - Tightly coupled to End-4/quickshell script expectations and a hardcoded path; no package/module, no pip metadata/venv semantics, no general NixOS value beyond an ad-hoc compatibility hack.

- **[User-space configuration & wrapped-packages strategy] Mutable-seed vs `mkOutOfStoreSymlink` split for KDE configs**
  - **Rejection reason**: Bespoke personal HM activation pattern, not a reusable upstream component/module.
    - Fetched `end4-home.nix`: uses `home.activation.cloneEnd4Dots` (`lib.hm.dag.entryAfter [ "writeBoundary" ]`) to clone pinned dots once and `cp` KDE files (`kdeglobals`, `dolphinrc`, `konsolerc`, `darklyrc`) only when missing, while other dirs use `config.lib.file.mkOutOfStoreSymlink`.
    - Standard ad-hoc mutable-seed workaround for app-rewritten files; no upstream module/package, specific to this repo's KDE file list and clone path (`~/.local/share/end4-dots`).

- **[Typography stack] Qt Quick distance-field rendering (`font.rendering = "qt"`) for Wayland fractional scaling**
  - **Source**: `github:vicinaehq/vicinae` (`extra/config.jsonc`, rev/`main` inspected 2026-12-27)
  - **Rejection reason**: Not superior to stock/default behavior and not a standalone adoptable NixOS component.
    - Inspected `extra/config.jsonc`: `font.rendering` supports `"qt"` (Qt distance-field) or `"native"`; comment explicitly states Vicinae picks the best backend per platform and defaults to `"qt"` on Linux ( `"native"` on macOS/Windows) because native rendering degrades under fractional scaling.
    - This is a Vicinae-internal config knob whose recommended Linux value is already the upstream default; no NixOS package/module/flake-level adoption beyond the already-verified Vicinae component.

- **[Unified theming engine & single-source-of-truth color palette] Vicinae TOML theme inheritance (`inherits`) + `matugen.toml` + `liquid_glass` material**
  - **Source**: `github:vicinaehq/vicinae` (`extra/theme-template.toml`, `extra/matugen.toml`, inspected 2026-12-27)
  - **Rejection reason**: Bundled claim is partially unverified and is an internal feature set of the already-verified Vicinae app, not a standalone NixOS component to adopt.
    - Confirmed real: `extra/theme-template.toml` shows `[meta] inherits = "vicinae-dark"`, partial palette sections (`colors.core/accents/syntax/main_window.dim`), and comments pointing to Vicinae theming docs; `extra/matugen.toml` exists as a Matugen template (`{{mode}}`, `{{colors.*}}`).
    - Not evidenced from inspected sources: the candidate's "compositor-aware `blur`/`liquid_glass` surface materials" claim (no `liquid_glass`/material key found in `extra/matugen.toml` or sampled theme/server sources). Also not a package/module/flake output — just app theme-system behavior.

- **[Audio subsystem, media routing, GPU & hardware acceleration] Stripped `whisper-cpp` Vulkan-only override (no `llama-cpp`)**
  - **Source**: `github:vicinaehq/vicinae` (`nix/vicinae.nix`, rev `fb4934c...` / inspected 2026-12-27)
  - **Rejection reason**: Internal packaging detail of the already-verified Vicinae flake package, not a standalone adoptable NixOS component/pattern for this config.
    - Confirmed real in `nix/vicinae.nix`: when building Vicinae, `whisper-cpp` is overridden (`withSDL=false`, `withFFmpegSupport=false`) to drop propagated llama-cpp inputs, add Linux Vulkan shaderc/headers/loader, set `GGML_VULKAN=isLinux`, `GGML_NATIVE=false`, disable examples/tests/installCheck.
    - This is consumed by Vicinae's own `withLocalAI` package path (`packages.x86_64-linux.with-local-ai` already exposed by the flake), not a reusable stock `nixpkgs` module/overlay-independent component. Stock `nixpkgs#whisper-cpp` (`1.9.5`, `MIT`, not broken) remains the baseline package.

- **[Privilege escalation & core system utilities] Polkit persistent authentication (`AUTH_ADMIN_KEEP` + `pidfd` assertions) (run0-sudo-shim flake module)**
  - **Source**: `github:LordGrimmauld/run0-sudo-shim` (`flake.nix`, rev inspected via raw `main` on 2026-12-27).
  - **Rejection reason**: Real but redundant/less clean than stock NixOS for this config.
    - Upstream flake `nixosModules.default` defines `security.polkit.persistentAuthentication` adding `AUTH_ADMIN_KEEP` for `org.freedesktop.systemd1.manage-units` (`subject.local && subject.active`), asserts `dbus >= 1.15.7` or `dbus-broker >= 34` for pidfd safety, and conditionally patches `pkgs.polkit < 127` with PR #533.
    - Stock `nixos/modules/security/run0.nix` already provides `security.run0.persistentAuth.{enable,enableRemote}` with the same `manage-units` + `AUTH_ADMIN_KEEP` rule shape (`subject.active` and optional `subject.local`) and no third-party flake module required.
    - Adopting the flake module duplicates/conflicts with stock `security.run0`/`security.polkit` integration and adds an extra flake input; the persistent-auth relaxation itself is a convenience/security tradeoff, not an unconditional improvement over stock prompt-every-time behavior.

- **[Typography stack] `fonts.fontconfig` (`hinting`, `subpixel.{rgba,lcdfilter}`, `localConf`) + `FREETYPE_PROPERTIES` (bundled tweak)**
  - **Source**: Stock `nixos/modules/config/fonts/fontconfig.nix` (local `nixpkgs` source inspected) + candidate-proposed `environment.sessionVariables.FREETYPE_PROPERTIES`.
  - **Rejection reason**: Not a standalone superior component; mixes stock-baseline options with an opinionated/legacy rendering hack.
    - Local `nixos/modules/config/fonts/fontconfig.nix` confirms options exist but defaults are already conservative/modern-baseline: `hinting.enable = true`, `hinting.autohint = false`, `hinting.style = "slight"`, `subpixel.rgba = "none"`, `subpixel.lcdfilter = "default"`, `localConf = ""` (plus `includeUserConf = true`, `allowType1 = false`, `useEmbeddedBitmaps = true`).
    - `rg`/grep in the same module found no `FREETYPE_PROPERTIES` handling; the proposed `truetype:interpreter-version=35|40` is an out-of-band env var tweak (legacy interpreter selection) rather than a declarative fontconfig-module capability, and its benefit is hardware/font-version dependent (not a universal LoDPI win).
    - As written, the candidate mostly restates stock NixOS knobs and adds a brittle global env override; keep fontconfig choices as hardware-verified config decisions, not a pre-verified component.

- **[Typography stack] `fonts.fontconfig` priority pipeline (`00`–`53`), `makeFontsCache`, & AppArmor abstraction (candidate as component)**
  - **Source**: Stock NixOS module `nixos/modules/config/fonts/fontconfig.nix`.
  - **Rejection reason**: Not a selectable superior component; this is stock NixOS fontconfig module baseline behavior/implementation. Adopting it means "use the default module", which is baseline not a discovery.
  - **Concrete proof (local module eval/inspection)**:
    - Defaults confirmed via `nixos/lib/eval-config.nix`: `antialias=true`, `hinting.enable=true`, `hinting.style="slight"`, `hinting.autohint=false`, `subpixel.rgba="none"`, `subpixel.lcdfilter="default"`, `allowType1=false`, `cache32Bit=false`, `localConf=""`, `defaultFonts.sansSerif=["DejaVu Sans"]`.
    - Module already implements the described pipeline (`makeFontsCache` -> `00-nixos-cache.conf`, render/local/defaultFonts/aliases/no-bitmaps/reject-type1 ordering, AppArmor `abstractions/fonts` includes). No alternative component or superiority claim beyond stock baseline.

- **[Display protocol, compositor, multi-monitor layout] `niri-flake` typed KDL DSL (`kdl.nix`) & build-time `niri validate`**
  - **Source**: `github:sodiboo/niri-flake` (`kdl.nix`, `flake.nix`).
  - **Rejection reason**: Feature is real in `niri-flake`, but the `sodiboo/niri-flake` wrapper is already rejected (stale/broken vs stock `nixpkgs` niri/uwsm/xwayland-satellite) and is not an adoptable integration surface for this config.
    - `kdl.nix` exists as claimed (pure-Nix KDL AST/types/serializer: `node`/`plain`/`leaf`/`magic-leaf`/`flag`, `serialize.*`, `kdl-*` types).
    - `github:sodiboo/niri-flake` still locked to rev `9ee3e13b60643448228353097880521658b2fe0e` (`2026-08-04`), with stale inputs (`niri-stable` 2025-08-30, `nixpkgs-stable` nixos-25.11-era, `xwayland-satellite-stable` 0.7). Prior/standing rejection evidence remains: local `nixpkgs` has `niri 26.04` / `xwayland-satellite 0.8.3` / `libdisplay-info 0.4.0` while `libdisplay-info_0_2` is missing (`error: 'legacyPackages.x86_64-linux.libdisplay-info_0_2' is not an attribute set`), conflicting with wrapper assumptions; stock `nixpkgs` already provides `programs/wayland/niri.nix` and `programs/wayland/uwsm.nix`.

- **[Monitor-calibrated sizing] `niri-flake` declarative output scale/on-demand VRR/cursor env propagation**
  - **Source**: `github:sodiboo/niri-flake` (`settings.nix`).
  - **Rejection reason**: niri-flake-wrapper-specific option surface; rejected with the stale/broken `sodiboo/niri-flake` wrapper. Not adoptable without taking the wrapper's stale/conflicting integration.
    - `settings.nix` contains the claimed option surface (per-output `scale`/position/VRR, cursor settings including hide-when-typing/hide-after-inactive-ms, etc.) as part of the flake's settings schema.
    - Wrapper remains stale/broken as above (`9ee3e13...`, 2026-08-04 lock; stale niri/xwayland-satellite pins vs local `nixpkgs` `niri 26.04`/`xwayland-satellite 0.8.3`; `libdisplay-info_0_2` absent in local `nixpkgs`). Stock `nixpkgs` niri module is the clean baseline integration path.

- **[Unified theming engine & single-source-of-truth color palette] `niri-flake` `homeModules.stylix` border+cursor bridge**
  - **Source**: `github:sodiboo/niri-flake` (`stylix.nix`).
  - **Rejection reason**: Real but tied to the rejected `sodiboo/niri-flake` wrapper/module shape; adopting it would require the stale/broken wrapper instead of stock `nixpkgs` niri integration.
    - `stylix.nix` is a small HM target: when Stylix+niri target enabled it sets `programs.niri.settings.cursor.{size,theme}` from `stylix.cursor` (mkDefault), disables `layout.focus-ring`, and enables `layout.border` with `base0D` active / `base03` inactive (mkDefault).
    - Same wrapper rejection applies (`sodiboo/niri-flake` lock `9ee3e13...`, 2026-08-04; stale/broken against current nixpkgs context; stock nixpkgs already has niri module). Feature is not independently packaged outside that wrapper.

- **[Flake / entry-point architecture & modular directory layout] `niri-flake` `parse-binds.nix` + `memo-binds.nix` Rust Action parser**
  - **Source**: `github:sodiboo/niri-flake` (`parse-binds.nix`, `memo-binds.nix`, rev `9ee3e13b60643448228353097880521658b2fe0e`, `2026-08-04 15:28:25 UTC`).
  - **Rejection reason**: Real niri-flake-internal mechanism, but not a standalone adoptable component and tied to the already-rejected stale/broken `sodiboo/niri-flake` wrapper.
    - Confirmed `parse-binds.nix` exists and parses upstream `binds.rs` `pub enum Action` in pure Nix (filters `#[knuffel(skip)]`, kebab-cases names, emits arg/list/prop action metadata); `memo-binds.nix` exists as generated cache ("caches output of `parse-binds.nix` for the latest niri-unstable").
    - Not usable outside `niri-flake`'s own DSL/action/docs pipeline (no nixpkgs package/module/independent flake output). Wrapper remains stale/broken vs local `nixpkgs`: niri-flake pins `niri-stable` v25.08 / `niri-unstable` `feb3e43` (2026-08-02) / `xwayland-satellite-stable` v0.7 / `xwayland-satellite-unstable` 0.8.2 / `nixpkgs-stable` nixos-25.11, while local `nixpkgs` has `niri 26.04` and `xwayland-satellite 0.8.3`; `libdisplay-info_0_2` is absent in local nixpkgs (`error: 'legacyPackages.x86_64-linux.libdisplay-info_0_2' is not an attribute set`) against wrapper assumptions. Stock `nixpkgs` already provides `programs/wayland/niri.nix` and `programs/wayland/uwsm.nix`.

- **[Cross-toolkit visual parity] `umbriel-shell-material-v1` Wayland protocol (v3)**
  - **Source**: `github:noctalia-dev/umbriel` (`protocols/umbriel-shell-material-v1.xml`, rev `2c892bb8aaa3963b1446d2fe74d066c5259e9223`, `2026-12-26`).
  - **Rejection reason**: Real protocol, but an internal feature of already-verified Umbriel (not a separately selectable NixOS component/package/module/flake input).
    - Confirmed protocol exists (`umbriel_shell_material_manager_v1` v3 / `umbriel_shell_material_v1` v3) with `get_material`, `set_bar`/`set_bar_body`, `set_panel`, `set_detached`, `set_popup_shadow`, `set_alpha_blur`, `set_frame`, `clear` requests as described.
    - Delivered inside `nixpkgs#umbriel` `1.1.0` (already verified) / upstream Umbriel source; no standalone nixpkgs package or independent adoption surface. Selecting Umbriel already captures this capability.

- **[Cross-toolkit visual parity] Umbriel native XSETTINGS + `xwayland_native_resolution`**
  - **Source**: `github:noctalia-dev/umbriel` (`examples/config.toml`, rev `2c892bb8aaa3963b1446d2fe74d066c5259e9223`, `2026-12-26`).
  - **Rejection reason**: Real Umbriel runtime/config feature, but not a standalone component to verify/adopt separately; it is part of already-verified Umbriel.
    - Confirmed in `examples/config.toml`: `[general]` supports `xwayland_native_resolution = true` ("Sharp X11 apps and games on scaled outputs; they see physical resolutions"), `xwayland_xsettings` (default on; "XSETTINGS shares scale and cursor settings with X11 applications" and can supply font/icon theme via `umbriel xwayland-settings`; disable for external `xsettingsd`), and `xwayland_primary_output`.
    - No separate package/module/flake input; capability comes with `nixpkgs#umbriel` `1.1.0` / verified Umbriel compositor choice.

- **[Display protocol, compositor, multi-monitor layout] `umbrielfx` hard-forked scene graph & isolated effect slots**
  - **Source**: `github:noctalia-dev/umbriel` (`umbrielfx/README.md`, rev `2c892bb8aaa3963b1446d2fe74d066c5259e9223`, `2026-12-26`).
  - **Rejection reason**: Real internal Umbriel rendering subsystem, but not a standalone selectable NixOS component/package/module.
    - Confirmed `umbrielfx/README.md`: C/GLES2 hard fork of SceneFX pinned to one wlroots minor series (`-DWLR_PRIVATE=`), embedded shader char arrays, scene graph replaces wlroots scene graph completely, ABI prefix-extension tests (`tests/abi.c`), `ext_background_effect_v1` client blur path, FP16 linear/gamma-2.2/PQ SDR transfer policy, and transient vs persistent effect slots (culling/damage/scanout behavior).
    - Lives inside Umbriel source and is built/packaged as part of Umbriel (`nixpkgs#umbriel` `1.1.0` already verified), not as an independent nixpkgs package or flake output.

- **[User-space configuration & wrapped-packages strategy] Umbriel triple-module flake (NixOS + HM + Hjem)**
  - **Source**: `github:noctalia-dev/umbriel` (`flake.nix`, `nix/nixos-module.nix`, `nix/home-module.nix`, `nix/hjem-module.nix`, rev `2c892bb8aaa3963b1446d2fe74d066c5259e9223`, `2026-12-26`).
  - **Rejection reason**: Real flake surface, but not superior to stock `nixpkgs` for this config and adds flake/module divergence for mostly trivial gains.
    - Confirmed exports: `overlays.default`, `packages.{default,xdg-desktop-portal-umbriel}`, `devShells.default`, `formatter`, `homeModules.default`, `hjemModules.default`, `nixosModules.default`; inputs are `nixpkgs` (nixos-unstable channel tarball) + `xdg-desktop-portal-umbriel` (follows nixpkgs). NixOS module disables stock `programs/wayland/umbriel.nix`, wires `dconf`/graphical-desktop/polkit/sessionPackages/systemd user service (`restartIfChanged=false`, `enableDefaultPath=false`), adds `pkgs.tomlplusplus` + `pathsToLink`, and adds `xdg-desktop-portal-gtk` plus portal package. HM/Hjem modules only write `umbriel/config.toml` from `settings` (TOML attrset/string/path) and expose `package`; both remove `validateConfig` in favor of runtime validation.
    - Stock `nixpkgs` already provides `umbriel-1.1.0` / `xdg-desktop-portal-umbriel-1.1.0` and `nixos/modules/programs/wayland/umbriel.nix` (`programs.umbriel.{enable,package,portalPackage}`) with zero extra flake input; existing verified Umbriel entry already prefers stock `nixpkgs` unless tracking pre-release. HM/Hjem config-file wiring is trivial to reproduce locally, so the extra flake input + module divergence is not a genuine net win.

- **[Unified theming engine & single-source-of-truth color palette] Umbriel GLSL effect presets & material pools**
  - **Source**: `github:noctalia-dev/umbriel` (`examples/effects/`, e.g. `glass.toml`) / verified `nixpkgs#umbriel-1.1.0`
  - **Rejection reason**: Internal Umbriel feature/examples, not a standalone selectable NixOS package/module/flake input.
  - **Concrete proof**: `github:noctalia-dev/umbriel` is active (`main` `2c892bb8`, 2026-12-26) and `nixpkgs#umbriel` is already verified (`umbriel-1.1.0`, not broken); `examples/effects/` exists in the Umbriel repo (e.g. `glass.toml`). The declarative `[effects]`/`[effects.pool.*]` GLSL presets are shipped/configured inside Umbriel itself, not a separate component to add beyond the already-verified Umbriel package/module.

- **[Desktop portals, clipboard, screenshots, screen recording] `xdg-desktop-portal-umbriel` (dynamic PipeWire retargeting + region capture)**
  - **Source**: `github:noctalia-dev/xdg-desktop-portal-umbriel` (`v1.1.0`, MIT) / `nixpkgs#xdg-desktop-portal-umbriel-1.1.0`
  - **Rejection reason**: Real standalone package, but not a new selectable decision beyond the already-verified Umbriel stack; the listed capabilities are internal package features.
  - **Concrete proof**: `nixpkgs#xdg-desktop-portal-umbriel` -> `xdg-desktop-portal-umbriel-1.1.0`, `MIT`, `broken = false` (`pkgs/by-name/xd/xdg-desktop-portal-umbriel/package.nix`, maintainers `pyrox0`/`samiser`). Stock `nixos/modules/programs/wayland/umbriel.nix` already wires it by default as `portalPackage` (`xdg.portal.extraPortals` + `configPackages`). Upstream README confirms the claimed ScreenCast/Screenshot/GlobalShortcuts v2/InputCapture v2, region capture, and dynamic same-node PipeWire retargeting features, but these are internal to the already-default portal package, not a separate component to verify/select.

- **[Cross-toolkit visual parity] `umbriel-share-picker` live IPC theme subscription (`noctalia-ui` + `UMBRIEL_SOCKET`)**
  - **Source**: `github:noctalia-dev/xdg-desktop-portal-umbriel` (`src/picker/theme.cpp`, `lib/` noctalia-ui mirror)
  - **Rejection reason**: Internal build-time/UI feature of `xdg-desktop-portal-umbriel`, not a standalone package/module.
  - **Concrete proof**: `nixpkgs#umbriel-share-picker` is missing (`no attribute`). The picker is part of the `xdg-desktop-portal-umbriel` source/build (`README`: `-Dpicker=false` omits it; assets installed under `share/xdg-desktop-portal-umbriel/assets`); `src/picker/theme.cpp` implements the claimed `{"cmd":"subscribe","events":["theme"]}` `UMBRIEL_SOCKET` subscription and palette/`corner_radius_scale` handling inside that same package.

- **[System security, sandboxing, service hardening] Physical-approval-gated `GlobalShortcuts` v2 & `InputCapture` v2 portals**
  - **Source**: `github:noctalia-dev/xdg-desktop-portal-umbriel` (`README.md`, portal backend)
  - **Rejection reason**: Internal security/permission behavior of `xdg-desktop-portal-umbriel`, not a standalone selectable component.
  - **Concrete proof**: Upstream README documents the claimed physical-keyboard approval (virtual/emulated input rejected), opaque credential storage (`$XDG_STATE_HOME/xdg-desktop-portal-umbriel/global-shortcuts-credentials.json`, `0700`/`0600` atomic JSON), Ctrl+Alt+Escape emergency release, EIS FD forwarding without linking `libei` in daemon, and TOML `[global_shortcuts."<app>"]` overrides. These are capabilities of the already-packaged `xdg-desktop-portal-umbriel-1.1.0` portal backend (wired by `programs.umbriel`), not a separate NixOS component.

- **[Desktop portals, clipboard, screenshots, screen recording] Transform-aware packed-32 capture normalizer & hotspot math (`capture_transform.h`)**
  - **Source**: `github:noctalia-dev/xdg-desktop-portal-umbriel` (`src/wayland/capture_transform.h`)
  - **Rejection reason**: Internal implementation detail/header inside `xdg-desktop-portal-umbriel`, not a standalone selectable component.
  - **Concrete proof**: `src/wayland/capture_transform.h` in the portal source implements the claimed 8-transform `displayToBuffer`/`bufferToDisplay` mapping and overflow/overlap-checked `transformPacked32` row normalization; it ships inside the already-packaged `nixpkgs#xdg-desktop-portal-umbriel-1.1.0` portal backend, with no separate package/module/option to adopt.

- **[System security, sandboxing, service hardening] `pixbufWithGlycin` sandboxed image loader override (`glycin-loaders` + `bubblewrap`) (Luciole flake packaging)**
  - **Source**: `github:noctalia-dev/luciole` `nix/package.nix` (rev context `v1.3.0`, pushed `2026-12-26T16:32:43Z`, MIT, 2220 stars) / local `nixpkgs#luciole` `1.3.0`
  - **Rejection reason**: Brittle luciole-internal packaging override, not a standalone NixOS module/package.
    - Upstream `nix/package.nix` defines `pixbufWithGlycin = gdk-pixbuf.overrideAttrs ...` that **downgrades** `gdk-pixbuf` `2.44.8` -> `2.44.6` ("2.44.8 requires Glycin 2.2; the pinned collection provides its 2.1 API"), disables legacy loaders (`png/jpeg/gif/tiff/others/legacy_xpm`) and enables `-Dglycin=enabled -Dbuiltin_loaders=glycin`; also pins unstable `stb` (`f1c79c0`, `2025-10-26`).
    - Stock `nixpkgs#luciole` `1.3.0` (`pkgs/by-name/lu/luciole/package.nix`, MIT, `broken = false`) uses plain `gdk-pixbuf`/`librsvg` and has no `libglycin`/`glycin-loaders`/`bubblewrap` buildInput or pixbuf override.
    - `nixpkgs#gdk-pixbuf` = `2.44.8`; `nixpkgs#glycin-loaders` = `2.2.3` (real). The candidate is an app-specific build workaround, not an adoptable stack component.

- **[Desktop portals, clipboard, screenshots, screen recording] Luciole `FileChooser` portal (`dev.noctalia.luciole-chooser`)**
  - **Source**: `github:noctalia-dev/luciole` (`docs/user/file-picker.md`, v1.3.0) / `nixpkgs#luciole` `1.3.0`
  - **Rejection reason**: Internal capability of the `luciole` package, not a standalone selectable component/module.
    - Upstream docs confirm portal backend (`org.freedesktop.impl.portal.FileChooser=luciole;gtk`), portal file `share/xdg-desktop-portal/portals/luciole.portal`, chooser app ID `dev.noctalia.luciole-chooser`, GVfs FUSE path bridging, and chooser settings — all shipped inside the luciole app/package.
    - `nixpkgs#luciole` `1.3.0` is real (MIT, `broken = false`, `mainProgram = "luciole"`) but there is no separate portal package/module; upstream `nixos-module.nix` only installs the package. Wiring uses stock NixOS `xdg.portal.extraPortals`/`xdg.portal.config.*` (manual, as docs show). Cannot be adopted independently of choosing luciole.

- **[User-space configuration & wrapped-packages strategy] Immutable `config.toml` vs writable `settings.toml` + `luciole config validate`**
  - **Source**: `github:noctalia-dev/luciole` (`nix/config_file.nix`, `nix/home-module.nix`, `nix/hjem-module.nix`, v1.3.0)
  - **Rejection reason**: Luciole-specific module/config pattern, not a standalone stack component; no stock `nixpkgs` module.
    - Upstream `config_file.nix` validates declarative config at build time via `${luciole} config validate` (`pkgs.runCommand`) and HM/Hjem modules write immutable `xdg.configFile."luciole/config.toml"` while GUI overrides persist separately (`settings.toml` per docs).
    - Nixpkgs has no luciole NixOS/HM/Hjem module (`nixpkgs#luciole` is package-only). Upstream flake exposes `homeModules.default`/`hjemModules.default`/`nixosModules.default`, but this is app-tied behavior, not a reusable cross-stack component.

- **[Networking, Wi-Fi, DNS, firewall, Bluetooth] Native WS-Discovery SMB client (zero `wsdd` daemon) (Luciole)**
  - **Source**: `github:noctalia-dev/luciole` (`PACKAGING.md`, v1.3.0) / `nixpkgs#luciole` `1.3.0`
  - **Rejection reason**: Internal luciole feature, not a standalone component/service/package.
    - `PACKAGING.md`: "Luciole's native WS-Discovery client uses the linked libraries above; neither `gvfs-wsdd` nor a `wsdd`, `wsdd2` or `wsdd-native` package is required" (links `libcurl` + `libxml2`; only outgoing UDP multicast/replies).
    - Stock `nixpkgs#luciole` `1.3.0` already includes `curl` and `libxml2` buildInputs. The capability is baked into the luciole binary; there is no separate daemon/module to select.

- **[Cross-toolkit visual parity] Luciole `FollowsColorScheme=true` icon recoloring & live GNOME/GTK font sync**
  - **Source**: `github:noctalia-dev/luciole` (`docs/user/theming.md`, v1.3.0) / `nixpkgs#luciole` `1.3.0`
  - **Rejection reason**: Internal luciole theming behavior, not a standalone cross-toolkit component.
    - `docs/user/theming.md`: themes declaring `FollowsColorScheme=true` (Breeze, Tela, Colloid, etc.) are recolored using `colors.toml` palette (primary for folders, text color for monochrome icons); text follows GNOME `font-name` / GTK `gtk-font-name` and `text-scaling-factor` with live window updates.
    - This is app-internal rendering/theming logic inside luciole (`nixpkgs#luciole` `1.3.0`, MIT), not a reusable NixOS/HM module or standalone package for system-wide parity.

- **[Typography stack] `Google Sans Flex` variable UI sans (`end-4` 6-axis mirror vs upstream `google/fonts` v5.000)**
  - **Source**: `github:end-4/google-sans-flex` (`251aa5abd30496368f634e54ce2a508fe5a2fdfa`, `2025-11-18 10:43:44 +0100`, OFL-1.1 file present) / upstream `google/fonts/ofl/googlesansflex`
  - **Rejection reason**: Not available as a clean selectable component in local `nixpkgs` and no flake/module; adopting would mean vendoring a binary font blob from a personal mirror.
    - `nix eval nixpkgs#google-sans-flex` -> missing attribute; `nix search nixpkgs 'google.?sans.?flex'` -> no results.
    - `nixpkgs#google-fonts` is real (`google-fonts-0-unstable-2026-11-26`, store path `/nix/store/qaq9zswdjvhm6k53hya08iqlxpmzvvic-google-fonts-0-unstable-2026-11-26`) but `find <out> -iname '*GoogleSansFlex*'` returned no match.
    - `github:end-4/google-sans-flex` exists (HTTP 200) and contains only `GoogleSansFlex-VariableFont_GRAD,ROND,opsz,slnt,wdth,wght.ttf` (3,997,148 bytes) + `LICENSE` + `README.md` ("preserved 6 axis version..."); no `flake.nix`, no Nix package/module. Upstream `google/fonts` also carries Google Sans Flex (`ofl/googlesansflex`) but that is not packaged standalone in nixpkgs either.

- **[System security, sandboxing, service hardening] `glycin` v2.3-alpha sandboxed image/SVG/thumbnail pipeline (`GNOME/glycin`)**
  - **Source**: `https://gitlab.gnome.org/GNOME/glycin` (meson `version: '2.3.alpha'` on `main`; latest stable tags observed: `2.2.6`, `2.2.5`, ...; MPL-2.0 OR LGPL-2.1-or-later)
  - **Rejection reason**: Internal architecture of `glycin`/`glycin-loaders`, not a standalone selectable NixOS component; the "v2.3-alpha" framing is dev-branch, not a released/nixpkgs-packaged version.
    - Local `nixpkgs` packages are real/stable: `nixpkgs#libglycin` = `2.2.3`, `nixpkgs#glycin-loaders` = `2.2.3` (`broken = false`, `MPL-2.0 OR LGPL-2.1-or-later`, `https://gitlab.gnome.org/GNOME/glycin`), `nixpkgs#glycin-thumbnailer` = `2.2.3`.
    - Upstream `meson.build` on `main` reports `version: '2.3.alpha'` (no `2.3` release tag seen; tags reach `2.2.6`). The sandboxed out-of-process loader/thumbnail pipeline is intrinsic to glycin itself, not an independently addable config component.

- **[System security, sandboxing, service hardening] glycin `bwrap` + `seccomp`-BPF `memfd` + dynamic `RLIMIT_AS` sandbox**
  - **Source**: `https://gitlab.gnome.org/GNOME/glycin/-/blob/main/glycin-core/src/sandbox.rs` (glycin `2.3.alpha` dev branch)
  - **Rejection reason**: Internal glycin sandbox implementation detail, not a standalone selectable NixOS component/package/module.
    - Feature belongs to glycin's loader runtime (`glycin-core/src/sandbox.rs` in upstream source), shipped inside `nixpkgs#glycin-loaders`/`libglycin` (`2.2.3`, `broken = false`) rather than as a separately selectable component.
    - No independent `nixpkgs` package/module/option exposes "glycin bwrap/seccomp/memfd/RLIMIT_AS sandbox" as a user choice; adoption is "use glycin-loaders" (package-level), not this internal mechanism.

- **[Typography stack] glycin dynamic live-fontconfig sandbox mounting (`fontconfig.rs`)**
  - **Source**: `https://gitlab.gnome.org/GNOME/glycin/-/blob/main/glycin-core/src/fontconfig.rs` (glycin `2.3.alpha` dev branch)
  - **Rejection reason**: Internal glycin loader behavior, not a standalone selectable NixOS component.
    - Described fontconfig bind-mount/cache behavior is an implementation detail of glycin's sandboxed loaders (upstream `glycin-core/src/fontconfig.rs`), not a separate package/flake/module option in `nixpkgs`.
    - `nixpkgs` exposes glycin as `libglycin`/`glycin-loaders`/`glycin-thumbnailer` (`2.2.3`); there is no independent "glycin fontconfig sandbox mounting" component to verify/select.

- **[Cross-toolkit visual parity] Pure-Rust `glycin-image-rs` + `moxcms` multithreaded ICC engine**
  - **Source**: `https://gitlab.gnome.org/GNOME/glycin/-/blob/main/glycin-loaders/glycin-image-rs/Cargo.toml` (glycin `2.3.alpha` dev branch)
  - **Rejection reason**: Internal loader/backend implementation detail inside glycin, not a standalone selectable NixOS component.
    - `glycin-image-rs` is one loader shipped within the glycin project/package set (`nixpkgs#glycin-loaders` `2.2.3`, `broken = false`); its Rust crate/ICC decoder choices are not separately packaged/selectable in NixOS config.
    - Candidate describes internal crate composition (zune-jpeg/jxl/hayro-jpeg2000/moxcms/etc.), which cannot be adopted independently of the glycin package version/build.

- **[Cross-toolkit visual parity] Zero-Python multi-profile Pywalfox native messaging host (`noctalia firefox-theme`)**
  - **Source**: `github:noctalia-dev/noctalia` (`src/theme/firefox_theme/firefox_theme.cpp`, rev/HEAD `main` inspected; `nixpkgs#noctalia` `5.8.0`, already verified as whole component)
  - **Rejection reason**: Internal implementation detail of already-verified `noctalia`, not an independently selectable NixOS package/module/flake input.
  - **Concrete proof**: `firefox_theme.cpp` (fetched raw `main`) confirms the claimed C++ stdio native messaging host (`kHostVersion = "noctalia-2.9.0-compat"`, 4-byte LE JSON/native messaging wiring, `poll()`/`inotify`/atomic command file/legacy `/tmp/pywalfox_socket_<uid>` flow present in source). Adopting it separately is not actionable; it ships only as part of `noctalia` (`nixpkgs#noctalia` `5.8.0`, `MIT`+`Apache-2.0`, already in VERIFIED).

- **[User-space configuration & wrapped-packages strategy] NixOS store-path-safe native messaging manifest ownership (`manifest.cpp`)**
  - **Source**: `github:noctalia-dev/noctalia` (`src/theme/firefox_theme/manifest.cpp`)
  - **Rejection reason**: Internal implementation detail of already-verified `noctalia`, not an independently selectable component.
  - **Concrete proof**: `manifest.cpp` confirms description-tag ownership check (`Noctalia Pywalfox native messaging host` / `kDescription`) and store-path-safe refresh via `std::filesystem::weakly_canonical(hostExecutable, ec)` before writing `pywalfox.json` (`name/description/path/type/allowed_extensions`). No standalone package/module/option; bundled inside `noctalia`.

- **[Cross-toolkit visual parity] XDG-aware Firefox `profiles.ini` discovery & dynamic CSS hook (`css.cpp`)**
  - **Source**: `github:noctalia-dev/noctalia` (`src/theme/firefox_theme/css.cpp`, `assets/firefox_theme`)
  - **Rejection reason**: Internal implementation detail of already-verified `noctalia`, not independently selectable; also carries UX caveats noted by candidate.
  - **Concrete proof**: `css.cpp` confirms `profile_path` override, XDG `$XDG_CONFIG_HOME/firefox/profiles.ini` then legacy `~/.mozilla/firefox/profiles.ini` resolution (`[Install*] Default=` then `Profile0` path). Feature is only available as part of `noctalia` (already verified). Candidate's own caveats remain: shipped theme CSS can force scrollbar hiding/bold tabs/menus/fixed font sizing (not a clean standalone theming component).

- **[Essential GUI apps] `zen-browser-flake` beta/twilight `p11-kit-trust` & Gecko-milestone shim details**
  - **Source**: `github:0xc000022070/zen-browser-flake` (`package.nix`, rev `72a8b125a9551521244c01efec3221317a69d547`, `2026-12-26`; flake already verified as whole)
  - **Rejection reason**: Internal packaging implementation details of already-verified `zen-browser-flake`, not an independently selectable component/module.
  - **Concrete proof**: `package.nix` confirms `SecurityDevices."System Trust" = "${p11-kit}/lib/pkcs11/p11-kit-trust.so"` policy injection (additive NSS trust, Linux-only), `patchelfUnstable` use for `--no-clobber-old-sections`, and prebuilt tarball repackaging/wrapper flow. The candidate's `wrap-zen.nix` filename was not found by repo tree grep (`wrap*` no match via GitHub API tree); regardless, these are flake internals, not a separate nixpkgs/flake component to adopt beyond the already-verified Zen flake.

- **[User-space configuration & wrapped-packages strategy] Zen declarative browser state updater (`state-writer.nix` + `presets/cleanup.nix`)**
  - **Source**: `github:0xc000022070/zen-browser-flake` (`hm-module/lib/state-writer.nix`, `hm-module/presets/cleanup.nix`, rev `72a8b125a9551521244c01efec3221317a69d547`)
  - **Rejection reason**: Internal HM-module implementation details of already-verified `zen-browser-flake`, not independently selectable.
  - **Concrete proof**: `state-writer.nix` confirms guarded mozlz4a+jq state pipeline (`lsof` lock-file skip when browser running, backup/restore, temp-file cleanup trap, optional compressed round-trip, `initialFile` bootstrap, `postApply`). `presets/cleanup.nix` confirms `presets.managedPrefNames` bus + prefs-cleaner activation to reset un-baked preset prefs via tracked `zen-prefs-nix-managed.json`. Useful behavior, but only consumable as part of the verified Zen HM module (not a standalone component).

- **[Cross-toolkit visual parity] Zen Browser declarative Boosts, `prefers-color-scheme` alignment, & Catppuccin/Sine presets (`zen-browser-flake`)**
  - **Source**: `github:0xc000022070/zen-browser-flake` (`hm-module/boosts.nix`, `hm-module/presets/catppuccin.nix`, `hm-module/sine.nix`, `hm-module/mods.nix`, rev `72a8b125a9551521244c01efec3221317a69d547`, `2026-12-26`)
  - **Rejection reason**: Real features, but internal HM-module options/behavior of the already-verified `zen-browser-flake` (not an independently selectable NixOS component/package). Verified claims remain as caveats/details of that flake.
    - `boosts.nix`: declarative per-host boosts (zaps/focus/CSS/JS) written via `state-writer.nix`/`stable-id` into `zen-boosts.jsonlz4` with managed-file cleanup.
    - `presets/catppuccin.nix`: symlinks pinned `catppuccin/zen-browser` theme and aligns `ui.systemUsesDarkTheme` / `zen.view.window.scheme` (`mkDefault`) because Zen's own dark mode does not flip `prefers-color-scheme`; warns when `userChrome` overrides import.
    - `sine.nix`: deploys Sine JS/bootloader files and activation-time mod install/update from sineorg/zen theme stores (curl + ETag probes); forces `sine.engine.auto-update = false`.
    - `mods.nix`: activation-time `curl` fetch/install from `zen-browser/theme-store` (imperative network fetch, not a pure Nix package source).

- **[Unified theming engine & single-source-of-truth color palette] `base16.nix` IFD-free YAML parser & `jd-diff-patch` verification**
  - **Source**: `github:SenchoPens/base16.nix` (`lib/util.nix`, rev `6f25db30fd031b5e4abc4731d538e76c2e268b4e`, `2026-10-17`)
  - **Rejection reason**: Real implementation detail of the already-verified `base16.nix` library, not an independently selectable NixOS component/flake input.
    - `lib/util.nix` `yaml2attrs` defaults to `use-ifd ? "never"`; "always" uses `yaml2json` derivation (`pkgs.yaml2json`), "never" parses via `fromYaml` and falls back with `msg.no-ifd-failed` when check fails.
    - `check-parsed-yaml` builds a derivation using `pkgs.jd-diff-patch` (`jd`) to compare `yaml2json` output vs parsed JSON and fails with `msg.incorrect-parsing-detected`.
    - `normalize-colors` / `convert-scheme-to-common-format` handle base16/base24/palette normalization used by scheme parsing.

- **[Unified theming engine & single-source-of-truth color palette] `base16.nix` callable scheme attrset & Base24/mnemonic projection**
  - **Source**: `github:SenchoPens/base16.nix` (`lib/mk-scheme-attrs.nix`, rev `6f25db30fd031b5e4abc4731d538e76c2e268b4e`, `2026-10-17`)
    - `mk-scheme-attrs.nix` returns scheme attrs combining populated colors/meta plus `outPath` (YAML text file) and `__functor` that calls `mkTheme` (accepts flake input as `templateRepo` or attr args) with `scheme = self`.
    - Provides `override` preserving `check`/`withHashtag` via `override-scheme-attrs`; uses `mkBase24`/`colors` helpers for Base16/Base24/mnemonic projections.

- **[Essential GUI apps] `nixpille-helium` GPG-verified upstream binary packaging & Qt6/VA-API `makeWrapper`**
  - **Source**: `github:cjavad/nixpille-helium` (`package.nix`, `update.sh`, `sources.json`, rev `2c8f3ece5f62e22c4587aef0a076d22cdd73129f`, `2026-12-18`)
  - **Rejection reason**: Real packaging details of the already-verified `nixpille-helium` flake, not an independently selectable NixOS component/package separate from that flake.
    - `update.sh` fetches latest `imputnet/helium-linux` release, imports/checks GPG key `BE677C1989D35EAB2C5F26C9351601AD01D6378E`, verifies detached `.asc` signatures, hashes tarballs with `nix hash file --sri`, and writes `sources.json`.
    - `package.nix` fetches arch-specific `helium-${version}-${arch}_linux.tar.xz` (`x86_64`/`aarch64`), uses `autoPatchelfHook` + `qt6.wrapQtAppsHook` with `dontWrapQtApps = true`, ignores bundled `libQt5*.so.5` shims via `autoPatchelfIgnoreMissingDeps`, and composes wrapper with `qtWrapperArgs`, `LD_LIBRARY_PATH` including `libGL/libva/pipewire/libpulseaudio`, and `--enable-features=VaapiVideoDecodeLinuxGL,VaapiVideoEncoder`.

- **[Essential GUI apps] Helium privacy-proxy declarative extension manifest (`hm-module.nix`, `nixpille-helium`)**
  - **Source**: `github:cjavad/nixpille-helium` (`hm-module.nix`, rev `2c8f3ece5f62e22c4587aef0a076d22cdd73129f`, already-verified flake)
  - **Rejection reason**: Internal HM-module capability of the already-verified `nixpille-helium` flake, not an independently selectable component.
    - Inspected `https://raw.githubusercontent.com/cjavad/nixpille-helium/main/hm-module.nix`: declares `programs.helium.extensions` (writes `~/.config/net.imput.helium/External Extensions/<id>.json` with `external_update_url` defaulting to `https://services.helium.imput.net/ext` or local `external_crx`+`external_version`), `dictionaries` (links into `Dictionaries/`), `nativeMessagingHosts` (symlink-joined into `NativeMessagingHosts/`), and `commandLineArgs` wrapped via `pkgs.runCommand` + `makeWrapper --add-flags ${lib.escapeShellArg (lib.concatStringsSep " " cfg.commandLineArgs)}`.
    - Candidate caveats confirmed by source: no `policies`/`BrowserThemeColor` option; `commandLineArgs` are concatenated then single-escaped into one `--add-flags` argument.
    - Flake/package was already verified in `state/VERIFIED.md` ("Helium Browser (flake `cjavad/nixpille-helium`)"); this entry adds no separate package/flake to adopt.

- **[Cross-toolkit visual parity] `adw-gtk3` v6.5 (libadwaita 1.9 GTK3/GTK4 parity + named-color & accent API)**
  - **Source**: `nixpkgs#adw-gtk3` (`6.5`) / `github:lassekongo83/adw-gtk3`
  - **Rejection reason**: Duplicate/already covered by existing verified entry; no new independently adoptable component.
    - `nix eval --no-write-lock-file --json nixpkgs#adw-gtk3` -> `adw-gtk3-6.5`, `LGPL-2.1-only`, `broken = false`, homepage `https://github.com/lassekongo83/adw-gtk3`.
    - GitHub API: `lassekongo83/adw-gtk3` not archived, `LGPL-2.1`, created `2021-12-27`, pushed `2026-05-07T05:53:32Z`, updated `2026-12-24T03:26:41Z`; latest release tag `v6.5` (`published_at 2026-05-07T06:00:31Z`).
    - README confirms GTK3 libadwaita port, Flatpak install/override guidance, and GTK4 non-libadwaita app caveat (`xdg-data/themes` exposure / `gtk-4.0/settings.ini` workaround); customization points to `adw-colors`.
    - Already verified as part of `state/VERIFIED.md` entry "**[Cross-toolkit visual parity] `adw-gtk3 + Flatpak theme flattening + qtct/Base16Kvantum`**" (same `nixpkgs#adw-gtk3` `6.5`).

- **[Cross-toolkit visual parity] `adw-colors` (GTK named-color override layer & `accent-color-changer`)**
  - **Source**: `github:lassekongo83/adw-colors` (`main`)
  - **Rejection reason**: Not a packaged/flake Nix component; manual imperative script mutates user config and is incompatible with full themes.
    - `nix eval nixpkgs#adw-colors` / `nix search nixpkgs '^adw-colors$'` -> no attribute/result in local `nixpkgs`.
    - GitHub API: `lassekongo83/adw-colors` exists, not archived (`pushed_at 2025-03-14T15:18:25Z`, `updated_at 2026-12-20T15:21:15Z`, license `GPL-3.0`).
    - Inspected `scripts/accent-color-change/accent-color-change.sh`: interactive `sh` script using `gsettings set org.gnome.desktop.interface accent-color ...`, backs up then unlinks/overwrites `~/.config/gtk-3.0/gtk.css` and `~/.config/gtk-4.0/gtk.css`, writes hardcoded accent CSS; README warns it "will overwrite..." and "is incompatible with any of the other themes in this repository" and needs manual Flatpak overrides.
    - No NixOS/HM module, no flake, no declarative install path; adoption would require imperative home-file mutation/hook outside clean Nix config.

- **[Cross-toolkit visual parity] `adw-colors` dual GTK3/GTK4 Dart Sass bridge (`color-mix` / `hsl(from ...)`)**
  - **Source**: `github:lassekongo83/adw-colors` (`src/sass/abstracts/_functions.scss`)
  - **Rejection reason**: Internal build-time implementation detail of the non-adoptable `adw-colors` theme repo, not a standalone NixOS component.
    - Inspected `src/sass/abstracts/_functions.scss`: defines `gtkalpha`/`gtkmix`/`gtkshade` switching on `$toolkit` (`gtk4` emits `color-mix(in srgb, ...)` / `hsl(from ...)`; else emits GTK3 `alpha()`/`mix()`/`shade()`), confirming the claimed mechanism.
    - This is source Sass helper code inside `adw-colors` (no `nixpkgs` package, no flake/module, no independent runtime artifact); cannot be selected/adopted separately from the rejected `adw-colors` theming workflow.

- **[Unified theming engine & single-source-of-truth color palette] `tinted8` (styling-spec 0.2.0) three-layer scheme format (`tinted-theming/schemes` spec-0.11)**
  - **Source**: `github:tinted-theming/schemes` branch `spec-0.11` (`tinted8/`)
  - **Rejection reason**: Draft/branch-only scheme format, not released/mainline and not an adoptable NixOS component/tooling path today.
    - `https://api.github.com/repos/tinted-theming/schemes/contents/tinted8?ref=spec-0.11` lists 11 YAML files (e.g. `catppuccin-mocha.yaml`, `catppuccin-latte.yaml`, ...).
    - Sample `tinted8/catppuccin-mocha.yaml` confirms `scheme.system: "tinted8"`, `scheme.supports.styling-spec: "0.2.0"`, top-level `variant`, `palette` (named colors incl. `black-dim`/`cyan-dim`), and `syntax` tokens; no `ui` section present in sampled file despite candidate claim.
    - `spec-0.11` `scripts/lint` validates only `supported_schemes_systems="base16 base24"`; branch README documents only `base16`/`base24`.
    - No `nixpkgs` package/module integration evidenced; format is early/draft (branch-only) so not a clean adoptable component for this config now.

- **[Unified theming engine & single-source-of-truth color palette] Upstream design-token generator (`@primer/primitives` → `tinted8`/`base16`/`base24`)**
  - **Source**: `github:tinted-theming/schemes` (`spec-0.11` branch, `scripts/generate-github-schemes.mjs`)
  - **Rejection reason**: Not an adoptable NixOS config component; internal CI/generator script on a draft/protected branch, tied to the already-rejected tinted8/spec-0.11 ecosystem.
    - `https://raw.githubusercontent.com/tinted-theming/schemes/spec-0.11/scripts/generate-github-schemes.mjs` exists (confirmed: Node script regenerating GitHub base16/base24 schemes from pinned `@primer/primitives`).
    - GitHub API confirms branch `spec-0.11` exists and is `protected=true` (draft/spec branch context; previously rejected as early/branch-only/not adoptable).
    - No `nixpkgs` package/module and no standalone flake output; adopting would mean vendoring an upstream repo script, not selecting a clean component.

- **[Cross-toolkit visual parity] `gen_icons_css.py` inline `context-fill` SVG icon pipeline (`firefox-gnome-theme`)**
  - **Source**: `github:rafaelmardojai/firefox-gnome-theme` (`theme/icons/gen_icons_css.py`)
  - **Rejection reason**: Internal build script of `firefox-gnome-theme`, not a standalone selectable package/module/flake component.
    - `https://raw.githubusercontent.com/rafaelmardojai/firefox-gnome-theme/master/theme/icons/gen_icons_css.py` exists (confirmed: Python script generating `--gnome-icon-*` CSS vars from symbolic SVGs, rewriting fills/strokes to `context-fill`/`context-stroke`).
    - No `nixpkgs` attr/module and no independent flake output; functionality ships inside the verified `firefox-gnome-theme` package/source and cannot be adopted separately.

- **[Typography stack] `Google Sans Flex` v6.000 (`SPAC` spacing axis + `cut_instances.py` optical-size slices)**
  - **Source**: `github:googlefonts/googlesans-flex` (`OFL-1.1`)
  - **Rejection reason**: Real upstream font repo, but not cleanly packaged/selectable in `nixpkgs` for this config and key "component" claims are upstream build-script details.
    - GitHub API: `googlefonts/googlesans-flex` pushed `2026-12-11`, not archived, license `OFL-1.1`.
    - `nix eval nixpkgs#google-sans-flex.version` -> missing attribute; `nix search nixpkgs 'google.?sans'` returned no matching package. `nixpkgs#google-fonts` exists (`0-unstable-2026-11-26`, mixed license) but does not expose Google Sans Flex v6.000 as a named/selectable standalone component.
    - Candidate's `cut_instances.py`/SPAC workflow is repo build tooling (not a NixOS module/package); adoption would require manual fetch/packaging. Candidate also notes stale `metadata/METADATA.pb` and 39-Latin-language coverage only.

- **[Typography stack] Rust font build & QA toolchain (`fontc` + `fontspector` + `autobase-cli` + `shaperglot`)**
  - **Source**: `googlefonts/fontc`, `googlefonts/fontspector`, `googlefonts/autobase-cli`/`shaperglot` (per Google Sans Flex Makefile context)
  - **Rejection reason**: Not a cohesive adoptable NixOS config component; it's a font-build/QA dev toolchain with mixed `nixpkgs` availability.
    - `nixpkgs#fontc` -> `0.6.0`, `Apache-2.0`, `broken = false`, `https://github.com/googlefonts/fontc`.
    - `nixpkgs#shaperglot` -> `1.2.2`, `Apache-2.0`, `broken = false`, `https://github.com/googlefonts/shaperglot`.
    - `nixpkgs#fontspector` -> missing attribute. `nixpkgs#autobase-cli` -> missing attribute.
    - Bundle cannot be adopted as one clean, fully-packaged component; only a subset is present in stock `nixpkgs`.

- **[Cross-toolkit visual parity] `thunderbird-gnome-theme` libadwaita CSS (`rafaelmardojai/thunderbird-gnome-theme`)**
  - **Source**: `github:rafaelmardojai/thunderbird-gnome-theme` (HEAD `c61b897554b5631c042c5e3c4b76cc021a9890b7`, `pushed_at: 2026-04-03T15:01:33Z`, default branch `master`)
  - **Rejection reason**: Stale/WIP, not packaged, and high compatibility risk versus current Thunderbird; imperative install model.
    - GitHub API: not archived/disabled, license `Unlicense` (`spdx_id: Unlicense`), but **no releases/tags API releases** (releases endpoint empty) and last commit `2026-04-03` ("feat: adjust theme variables").
    - README declares WIP/alpha risk (`"BE AWARE: This theme is a work in progress"`, disclaimer about unsupported upstream behavior) and states support target as Thunderbird stable release `115` (stale target); install uses imperative `scripts/auto-install.sh` / `scripts/install.sh` that mutate profile dirs and `user.js`.
    - Not in local `nixpkgs` (`nix search nixpkgs thunderbird gnome` no match; `nix eval nixpkgs#thunderbird-gnome-theme` attribute missing). No flake/module surfaced. Would require manual vendoring/packaging plus profile/chrome wiring for uncertain TB-version compatibility; inferior adoption profile to already-verified `firefox-gnome-theme` (`nixpkgs#firefox-gnome-theme` `157.1`).
