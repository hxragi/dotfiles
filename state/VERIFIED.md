# Verified

- **[Unified theming engine & single-source-of-truth color palette] `stylix` (`nix-community/stylix`)**
  - **Source**: `github:nix-community/stylix` (MIT license)
  - **Upstream recency**: rev `f65f62832a895a0c7afa81181a163d285aaf3e0f` (`2026-12-26 17:53:23 UTC`, actively maintained)
  - **Local verification (Lix 2.95.4, `x86_64-linux`)**:
    - `nix flake metadata --no-write-lock-file --json github:nix-community/stylix` -> exit `0` (store path `/nix/store/ff5r3byxj26xi9b5988cz3bx3mbkq9nz-source`)
    - `nix eval --no-write-lock-file --json github:nix-community/stylix#nixosModules --apply builtins.attrNames` -> `["default","stylix"]`
    - `nix eval --no-write-lock-file --json github:nix-community/stylix#homeModules --apply builtins.attrNames` -> `["default","stylix"]`
    - `nix eval --no-write-lock-file --json github:nix-community/stylix#packages.x86_64-linux --apply builtins.attrNames` -> exit `0`; exposes `palette-generator`, `doc`, and per-target `testbed:*:{cursorless,dark,imageless,light,schemeless}` checks across 108 target modules in `modules/`
    - Inspected `stylix/home-manager-integration.nix`: confirms `homeManagerIntegration.followSystem` (`default = true`) and `autoImport` (`default = true`) propagate `base16Scheme`, `polarity`, `cursor`, `icons`, `fonts`, `image`, `imageScalingMode`, `opacity`, `override`, `autoEnable`, `enable`, `enableReleaseChecks`, and `targets.qt.platform` from `osConfig`, and auto-disables `stylix.overlays.enable` in HM when `home-manager.useGlobalPkgs = true`.
  - **Advantage over stock default**: Stock NixOS/HM has no unified theming framework; Stylix provides a single declarative source of truth (base16 palette, polarity, fonts, cursor, icons, opacity) across 108 NixOS/HM targets with `nix-community.cachix.org` binary cache support.
  - **Caveats to track during architecture selection**:
    - Pulls 14 flake inputs (including `nur`, `gnome-shell` locked to `50.1`, `firefox-gnome-theme`); use `inputs.nixpkgs.follows = "nixpkgs"` to avoid duplicate `nixpkgs` evaluation.
    - Ships `nixosModules`, `homeModules`, `darwinModules`, `nixOnDroidModules` — no native Hjem module.
    - Upstream documents two pinned inputs with TODOs in `flake.nix`: `base16-fish` (PR #16) and `base16-vim` (`SenchoPens/fromYaml#1`).

- **[Status bar, notification daemon, application launcher, OSD] `noctalia` (`noctalia-dev/noctalia`)**
  - **Source**: `nixpkgs#noctalia` (`5.8.0`) & `github:noctalia-dev/noctalia` (`VERSION` = `5.8.0`, MIT / Apache-2.0)
  - **Upstream recency**: rev `75567806512148785942533c525e9a6f11d6ee3b` (`2026-12-26 09:14:57 UTC`, actively maintained)
    - `nix eval --no-write-lock-file --json nixpkgs#noctalia` -> version `5.8.0`, license `MIT` + `Apache-2.0`, homepage `https://noctalia.dev`.
    - Stock `nixpkgs` includes `nixos/modules/programs/wayland/noctalia.nix` (and `nixos/modules/services/display-managers/noctalia-greeter.nix`).
    - Inspected `nixpkgs#noctalia.buildInputs` -> confirms **zero Qt and zero GTK dependencies**: `cairo`, `curl`, `fontconfig`, `freetype`, `glib`, `harfbuzz`, `jemalloc`, `libglvnd`, `libheif`, `libical`, `libjxl`, `libqalculate`, `librsvg`, `libsecret`, `libsndfile`, `libsodium`, `libwebp`, `libxkbcommon`, `libxml2`, `md4c`, `nlohmann_json`, `linux-pam`, `pango`, `pipewire`, `polkit`, `sdbus-cpp`, `stb`, `systemd-minimal-libs`, `tomlplusplus`, `wayland`, `wayland-protocols`, `wireplumber` (built via Meson/Ninja).
    - `nix flake metadata --no-write-lock-file --json github:noctalia-dev/noctalia` -> exit `0`, single input (`nixpkgs`), store path `/nix/store/chiqy1b6v3bs6w306jvxi06pz13s4spz-source`.
    - Inspected `flake.nix`: exports `overlays.default`, `packages.default`, `devShells.default`, `apps.default`, `nixosModules.default`, `homeModules.default`, and `hjemModules.default` (all cleanly scoped).
    - Inspected `nix/hjem-module.nix`: supports `programs.noctalia.settings` (TOML), `customPalettes` (JSON), and build-time validation via `noctalia config validate ${rawConfig}` in `pkgs.runCommand`.
  - **Advantage over stock default**: Stock NixOS has no unified Wayland desktop shell (users normally stitch together Waybar + Mako/SwayNC + Fuzzel/Rofi + Swaylock/Hyprlock + Swayidle + wlsunset + swww). Noctalia unifies them in a single native C/C++ OpenGL ES binary with zero Qt/GTK closure bloat, declarative TOML/JSON theming, and built-in validation.
    - Flake `nix/nixos-module.nix` disables `nixpkgs`'s `programs/wayland/noctalia.nix`: the flake module adds `Type = "notify"`, `after = [ "niri.service" "plasma-kwin_wayland.service" "umbriel.service" "wayland-session-waitenv.service" ]`, `before = [ "graphical-session.target" ]`, `restartTriggers`, and `!config.services.tuned.enable` guard on `power-profiles-daemon`, whereas stock `nixpkgs` adds `xdg.sounds.enable = true` (omitted by the flake module).
    - Flake `nix/package.nix` overrides `stb` to `unstable-2025-10-26` (`f1c79c02822848a9bed4315b12c8c8f3761e1296`).
    - `.#cuda` and `cudaSupport` are deprecated no-ops (`autoAddDriverRunpath` is always applied).

- **[Typography stack] `Atkinson Hyperlegible + IBM Plex Serif + Paper Mono + Noto Color Emoji`**
  - **Source**: Stock `nixpkgs` (`nixpkgs#atkinson-hyperlegible`, `nixpkgs#ibm-plex`, `nixpkgs#paper-mono`, `nixpkgs#noto-fonts-color-emoji`) — zero extra flake inputs.
    - `nixpkgs#atkinson-hyperlegible` -> `0-unstable-2021-04-29`, `OFL-1.1`, `broken = false` (note: newer `nixpkgs#atkinson-hyperlegible-next` `2.001-unstable-2025-02-21`, `OFL-1.1`, is also present in `nixpkgs`).
    - `nixpkgs#ibm-plex` -> `0-unstable-2026-11-18`, `OFL-1.1`, `broken = false`; supports selective `families` argument (avoids installing unneeded CJK/script variants) with `out`/`webfont` outputs.
    - `nixpkgs#paper-mono` -> `1.000`, `OFL-1.1`, `broken = false`, `https://github.com/paper-design/paper-mono` (`out`/`webfont` outputs).
    - `nixpkgs#noto-fonts-color-emoji` -> `2.051`, `OFL-1.1` + `Apache-2.0`, `broken = false` (note: legacy `noto-fonts-emoji` errors as renamed to `noto-fonts-color-emoji`).
  - **Advantage over stock default**: Replaces generic DejaVu/Liberation defaults with an accessibility-first UI sans, crisp editorial serif, modern design-focused monospace, and full color emoji fallback, all purely from stock `nixpkgs`.

- **[Cursor theme & icon theme] `Bibata-Modern-Ice + Papirus/Papirus-Dark`**
  - **Source**: Stock `nixpkgs` (`nixpkgs#bibata-cursors`, `nixpkgs#papirus-icon-theme`) — zero extra flake inputs.
    - `nixpkgs#bibata-cursors` -> `2.0.7`, `GPL-3.0-only`, `broken = false`, `https://github.com/ful1e5/Bibata_Cursor`.
    - `nixpkgs#papirus-icon-theme` -> `20260801`, `GPL-3.0-only`, `broken = false`, `https://github.com/PapirusDevelopmentTeam/papirus-icon-theme`.
  - **Advantage over stock default**: High-visibility Wayland-ready cursor paired with actively maintained (`20260801`) polarity-aware icon sets (`Papirus` / `Papirus-Dark`), strictly cleaner coverage than stock `hicolor`/`Adwaita`.

- **[Wallpaper / lockscreen / greeter visual consistency] `awww` (successor to `swww`)**
  - **Source**: Stock `nixpkgs` (`nixpkgs#awww`, `https://codeberg.org/LGFae/awww`)
  - **Upstream recency**: `v0.12.1` (latest stable upstream release as of mid-2026) matches local `nixpkgs`.
    - `nixpkgs#awww` -> `0.12.1`, `GPL-3.0`, `broken = false` (`rustPlatform.buildRustPackage` with `lz4`, `libxkbcommon`, `wayland-protocols`, `wayland-scanner` + manpages and bash/fish/zsh completions).
    - `nixpkgs#swww` emits warning: `'swww' has been renamed to 'awww'` and aliases to `awww-0.12.1`.
    - No bundled NixOS module under `nixos/modules/programs/wayland/`.
  - **Advantage over stock default**: Modern, minimal Rust animated Wayland wallpaper daemon with runtime control and namespaces; replaces deprecated `swww`. Note: may be redundant if `noctalia` manages wallpapers natively.

- **[Status bar, notification daemon, application launcher, OSD] `Quickshell` (`quickshell.org`)**
  - **Source**: Stock `nixpkgs` (`nixpkgs#quickshell`, `https://quickshell.org`)
  - **Upstream recency**: `v0.3.2` (released `2026-10-08`, latest stable release) matches local `nixpkgs`.
    - `nixpkgs#quickshell` -> `0.3.2`, `LGPL-3.0-only`, `broken = false`.
    - `nixpkgs#quickshell.buildInputs` -> `qtbase`, `qtdeclarative`, `qtwayland`, `qtsvg`, `cli11`, `wayland`, `wayland-protocols`, `libdrm`, `mesa-libgbm`, `cpptrace`, `jemalloc`, `libxcb`, `linux-pam`, `pipewire`, `glib`, `polkit`.
    - No bundled NixOS module under `nixos/modules/`.
  - **Advantage over stock default**: Hardware-accelerated Qt6/QML Wayland shell toolkit with built-in PAM, PipeWire, and polkit integration (0.3.x+), strictly more flexible than static GTK/CSS bars like Waybar.
  - **Caveat**: Pulls the Qt6 stack (`qtbase`/`qtdeclarative`/`qtwayland`/`qtsvg`) and requires maintaining custom QML, unlike `noctalia` (`5.8.0`, zero Qt/GTK deps, turnkey validated config).

- **[Status bar, notification daemon, application launcher, OSD] `vicinae` (`vicinaehq/vicinae`)**
  - **Source**: Stock `nixpkgs#vicinae` (`0.31.2`) & `github:vicinaehq/vicinae` (`GPL-3.0-or-later`)
  - **Upstream recency**: rev `fb4934cdb1c563474922fd84aa406a8da1ac27dc` (`2026-12-25 23:09:01 UTC`); latest upstream release `v0.31.2` matches stock `nixpkgs`.
    - `nixpkgs#vicinae` -> `0.31.2`, `GPL-3.0-or-later`, `broken = false`.
    - `github:vicinaehq/vicinae` exports `nixosModules.default`, `homeManagerModules.default`, `overlays.default`, `packages.{default,with-soulver,with-local-ai}`, and configures Cachix (`https://vicinae.cachix.org`).
    - No bundled NixOS module under stock `nixpkgs/nixos/modules/`.
  - **Advantage over stock default**: Fast native C++/Qt Raycast-style extensible desktop launcher with Raycast/Vicinae extension API and optional Soulver/local-AI wrappers.
  - **Caveats**:
    - `nixpkgs#vicinae.buildInputs` pulls a heavy closure: `qtbase`, `qtdeclarative`, `qtimageformats`, `qtmultimedia`, `qtsvg`, `qtshadertools`, `qtwayland`, `layer-shell-qt`, `qtkeychain`, `nodejs`, `whisper-cpp`, `syntax-highlighting`, `cmark-gfm`, `glaze`, `libqalculate`, `libxml2`, `minizip`, `numen`.
    - Upstream flake embeds `nixConfig` extra substituters (untrusted warning unless accepted) and `soulver-cpp` pins a legacy `nixos-24.11` `nixpkgs-libxml2` input.
    - May be redundant if `noctalia`'s built-in launcher suffices.

- **[Terminal emulator & multiplexer] `Ghostty` (systemd mode)**
  - **Source**: Stock `nixpkgs#ghostty` (`1.4.0`, `MIT`, `https://ghostty.org/`)
  - **Upstream recency**: `v1.4.0` (released `2026-10-27`, latest stable release) matches local `nixpkgs`.
    - `nixpkgs#ghostty` -> `1.4.0`, `MIT`, `broken = false`.
    - `nixpkgs#ghostty.buildInputs` -> `oniguruma`, `libadwaita`, `libx11`, `gtk4-layer-shell`, `gstreamer`, `gst-plugins-good`, `gst-plugins-base`, `glslang`, `libglvnd`, `bzip2`, `fontconfig`, `freetype`, `harfbuzz`.
    - No bundled NixOS module in `nixpkgs`; Home Manager exposes `programs.ghostty.systemd.enable` (defaults to `true` on Linux) for D-Bus/systemd daemon activation (`ghostty +new-window`).
  - **Advantage over stock default**: GPU-accelerated modern terminal with 100% Kitty graphics protocol support (animations + relative placement), 70–90% scrollback text compression, 10 security fixes in `1.4.0`, and instant window spawning via systemd/D-Bus mode.
  - **Caveat**: Pulls GTK4/`libadwaita`/`gtk4-layer-shell` + GStreamer closure (heavier than pure-Wayland `foot`/`alacritty`).

- **[Essential GUI apps] `Zen Browser` (flake `0xc000022070/zen-browser-flake`)**
  - **Source**: `github:0xc000022070/zen-browser-flake` (not present in stock `nixpkgs`)
  - **Upstream recency**: rev `72a8b125a9551521244c01efec3221317a69d547` (`2026-12-26 04:58:15 UTC`, actively maintained).
    - `nixpkgs#zen-browser` -> does not exist in `flake:nixpkgs`.
    - Flake inputs are minimal (`nixpkgs` on `nixos-unstable`, `home-manager` following `nixpkgs`).
    - Exposes `packages.{beta,twilight,twilight-official,default}` (`beta` = `1.28b`, `twilight`/`twilight-official` = `1.29t`, Firefox base `162.0.2`), `homeModules.{beta,twilight,twilight-official,default}`, and `checks` test suites.
  - **Advantage over stock default**: Vertical-tab Firefox fork with declarative Home Manager module and automated daily/beta updates via `sources.json`; unavailable in stock `nixpkgs`.
  - **Caveat**: Repackages upstream prebuilt tarballs; provides Home Manager modules only (no NixOS module).

- **[Essential GUI apps] `Helium Browser` (flake `cjavad/nixpille-helium`)**
  - **Source**: `github:cjavad/nixpille-helium` (`GPL-3.0-only`, not present in stock `nixpkgs`)
  - **Upstream recency**: rev `2c8f3ece5f62e22c4587aef0a076d22cdd73129f` (`2026-12-18 11:56:30 UTC`); version `0.23.4.1` matches latest upstream `imputnet/helium-linux` release (`0.23.4.1`, Chromium `159.0.8154.112`).
    - `nixpkgs#helium` -> does not exist in `flake:nixpkgs`.
    - Single flake input (`nixpkgs`); exports `packages.{helium,default}`, `homeModules.default`, `overlays.default`.
  - **Advantage over stock default**: Privacy-focused lightweight Chromium-based browser with declarative HM module; unavailable in stock `nixpkgs`.
    - Flake's own `flake.lock` pins `nixpkgs` from `2026-05-05` (`549bd84d6279f9852cae6225e372cc67fb91a4c1`) — callers must set `inputs.nixpkgs.follows = "nixpkgs"`.
    - `package.nix` unpacks prebuilt tarballs via `autoPatchelfHook`, sets `autoPatchelfIgnoreMissingDeps` for bundled `libQt5*.so.5` shims, and unconditionally passes `--enable-features=VaapiVideoDecodeLinuxGL,VaapiVideoEncoder`.

- **[Core CLI replacements] `worktrunk` (`max-sixty/worktrunk`)**
  - **Source**: Stock `nixpkgs#worktrunk` (`0.84.0`, `MIT` + `Apache-2.0`, `https://worktrunk.dev/`) & `github:max-sixty/worktrunk` (`0.85.1`)
  - **Upstream recency**: rev `ec7262499d2db0fb6e3a0964cca0889a42a8219a` (`2026-12-26 13:17:18 UTC`, actively maintained; `Cargo.toml` version `0.85.1`, edition `2024`).
    - `nixpkgs#worktrunk` -> `0.84.0`, `MIT`/`Apache-2.0`, `broken = false`.
    - `github:max-sixty/worktrunk` exports `packages.x86_64-linux.{default,worktrunk,worktrunk-with-git-wt}` and `homeModules.default` (which gracefully defers to Home Manager 26.11's built-in `programs.worktrunk` and only overrides `package`).
  - **Advantage over stock default**: Stock `git worktree` lacks shell directory-switching integration, agent skill hooks, and ergonomic parallel-worktree workflows; `worktrunk` provides a dedicated Rust CLI (`wt`) with native Home Manager integration.
  - **Caveat**: Prefer stock `nixpkgs#worktrunk` (`0.84.0`) for zero extra flake inputs and Hydra binaries; the upstream flake pulls `crane` + `rust-overlay` + `flake-utils` (compiles from source unless cached).

- **[Secrets management & declarative state/persistence] `agenix` (`ryantm/agenix`)**
  - **Source**: `github:ryantm/agenix` (not in stock `nixpkgs`; backends `nixpkgs#age` `1.4.0` and `nixpkgs#rage` `0.13.0` are present)
  - **Upstream recency**: rev `60b6a60f2503f93d131b74c2f7f8600dc6ffbb28` (`2026-11-27 23:46:50 UTC`, actively maintained).
    - `nix flake metadata --no-write-lock-file --json github:ryantm/agenix` -> exit `0`, single input (`nixpkgs`).
    - `nixosModules` -> `["age","default"]`; `homeManagerModules` -> `["age","default"]`; also exports `darwinModules`, `overlays.default`, `packages.{agenix,default}`.
  - **Advantage over stock default**: Stock NixOS has no encrypted secret deployment mechanism (files in `/nix/store` are world-readable). `agenix` decrypts `.age` files at activation time using existing SSH host/user keys with minimal surface area.
  - **Caveat**: Flake's own `flake.lock` pins `nixos-26.05` — set `inputs.nixpkgs.follows = "nixpkgs"`.

- **[Unified theming engine & single-source-of-truth color palette] `base16.nix + tinted-theming/schemes` (`SenchoPens/base16.nix`)**
  - **Source**: `github:SenchoPens/base16.nix` (`MIT`) + stock `nixpkgs#base16-schemes` (`0-unstable-2026-01-15`, `MIT`, `https://github.com/tinted-theming/schemes`)
  - **Upstream recency**: `base16.nix` rev `6f25db30fd031b5e4abc4731d538e76c2e268b4e` (`2026-10-17 12:17:50 UTC`, actively maintained); `tinted-theming/schemes` is not a flake (no `flake.nix`), packaged in stock `nixpkgs#base16-schemes` (`broken = false`).
    - `nix flake metadata --no-write-lock-file --json github:SenchoPens/base16.nix` -> exit `0`, single explicit input (`fromYaml`, `flake = false`, lastModified `2024-11-18 21:47:06 UTC`) plus implicit `nixpkgs`.
    - Exports `lib`, `nixosModule`, `homeManagerModule`, `formatter` (singular legacy attr names, no `nixosModules.default`).
    - `nixpkgs#base16-schemes` -> `0-unstable-2026-01-15`, `MIT`, `broken = false`.
  - **Advantage over stock default**: Stock NixOS/HM has no native base16 scheme evaluation or Mustache template renderer; `base16.nix` provides pure-Nix (non-IFD by default) YAML scheme parsing with `mnemonic`, `withHashtag`, `toList`, and `__functor` helpers.
  - **Caveat**: Already a transitive input of verified `stylix`; `base16-schemes` in `nixpkgs` is dated `2026-01-15`.

- **[Unified theming engine & single-source-of-truth color palette] `Stylix wallpaper palette generator`**
  - **Source**: `github:nix-community/stylix` (`stylix/palette.nix` + `palette-generator/default.nix`, rev `f65f62832a895a0c7afa81181a163d285aaf3e0f`, `2026-12-26`)
    - Inspected `stylix/palette.nix` and `palette-generator/default.nix`: Haskell GHC (`JuicyPixels`, `json`, `random`, `vector-algorithms`) builds `palette-generator`, invoked via `pkgs.runCommand "palette.json"` and imported at eval time (`lib.importJSON cfg.generated.json`).
    - Pins `stylix/generated.json` only when `options.stylix.base16Scheme.highestPrio >= 1500` so GC retains generated palettes without running the generator when an explicit `base16Scheme` is set; also outputs `stylix/palette.json` and `stylix/palette.html`.
  - **Advantage over stock default**: Stock NixOS has no wallpaper-to-base16 palette extraction with GC-safe eval reuse and HTML preview.
  - **Caveat**: Triggers IFD and requires the GHC closure on first uncached run (cached via `nix-community.cachix.org`). Unneeded if using static schemes or `matugen`/`noctalia`.

- **[Cross-toolkit visual parity] `adw-gtk3 + Flatpak theme flattening + qtct/Base16Kvantum`**
  - **Source**: Stock `nixpkgs#adw-gtk3` (`6.5`, `broken = false`) + `github:nix-community/stylix` (`modules/gtk/hm.nix`, `modules/qt/hm.nix`)
    - `nixpkgs#adw-gtk3` -> `6.5`, `broken = false`.
    - `modules/gtk/hm.nix`: sets `adw-gtk3` + `gtk.css` for GTK3/4, flattens CSS directly into `~/.themes/${name}` for Flatpak apps, and targets `services.flatpak.overrides.global` when `nix-flatpak` is imported.
    - `modules/qt/hm.nix`: configures `qtct` (`qt5ctSettings`/`qt6ctSettings`), `standardDialogs` (incl. `xdgdesktopportal`), and builds `Base16Kvantum` (`kvconfig` + `svg`).
  - **Advantage over stock default**: Bridges GTK3/4, Flatpak, and Qt5/6 from one palette source; stock NixOS/HM leaves each toolkit unthemed and mismatched.
    - Without `nix-flatpak`, writes `xdg.dataFile."flatpak/overrides/global"` (warns of possible collisions).
    - `modules/qt/hm.nix` restricts `autoEnable = nixosConfig != null` (workaround for HM issue `#6565`) and warns that non-`qtct` platforms are currently unsupported (compare `qtengine`/`plasma-integration` still in `CANDIDATES.md`).
    - Rebuild-time static theming (no live polarity flip without rebuild).

- **[Flake / entry-point architecture & modular directory layout] `flake-parts + nix-systems + mkTarget/autoload pattern`**
  - **Source**: `github:hercules-ci/flake-parts` + `github:nix-systems/default` + `github:nix-community/stylix` (`stylix/autoload.nix`, `stylix/mk-target.nix`)
  - **Upstream recency & local verification (Lix 2.95.4, `x86_64-linux`)**:
    - `nix flake metadata --no-write-lock-file github:hercules-ci/flake-parts` -> rev `63bf28d1422cb81de4e64a29cb4c7b92ca5d97fc` (`2026-12-02 02:58:13`), single input `nixpkgs-lib` (`2026-11-29`).
    - `nix flake metadata --no-write-lock-file github:nix-systems/default` -> rev `d36eeed142f88b5a636f2e3856a53c61654cf29b` (`2026-10-06 02:57:03`), zero inputs.
    - Inspected `stylix/autoload.nix` and `stylix/mk-target.nix`: auto-discovers `modules/<target>/<platform>.nix`, injects `mkTarget` without `specialArgs`, and shadows `config.stylix` and `config.lib.stylix.colors` with `throw` guards to block unguarded cross-module access and prevent infinite recursion.
  - **Advantage over stock default**: Modularizes flake outputs cleanly without monolithic `flake.nix` boilerplate or fragile `specialArgs` plumbing.
  - **Caveat**: Full `mkTarget` shadowing is designed for large multi-target libraries (Stylix's 108 modules); for a single-host config, plain `flake-parts` + `nix-systems` is leaner.

- **[Disk partitioning, filesystem, bootloader, secure boot, initrd] `Limine bootloader (styled)`**
  - **Source**: Stock `nixpkgs#limine` (`12.12.0`, `broken = false`) + `nixos/modules/system/boot/loader/limine/limine.nix` + `stylix/modules/limine/nixos.nix`
    - `nixpkgs#limine` -> `12.12.0`, `broken = false`.
    - Confirmed NixOS module options: `boot.loader.limine.style.{wallpaperStyle,backdrop,graphicalTerminal.{palette,brightPalette,foreground,background,brightForeground,brightBackground}}`.
    - Inspected `stylix/modules/limine/nixos.nix`: cleanly wires base16 palette, wallpaper, and scaling mode; migrated legacy `useWallpaper` -> `image.enable` (`sinceRelease = 2605`).
  - **Advantage over stock default**: Modern graphical UEFI bootloader with declarative base16 palette and wallpaper purely from stock `nixpkgs`, replacing plain fbcon/GRUB visuals with zero extra flake inputs.
  - **Caveat**: Stylix maps `stretch`/`fill`/`fit` all to `"stretched"` (Limine only supports `"stretched"`, `"centered"`, `"tiled"`).

- **[Session/display manager, screen locker, idle daemon] `greetd + regreet (via cage)`**
  - **Source**: Stock `nixpkgs#greetd` (`0.10.3`), `nixpkgs#regreet` (`0.5.0`), `nixpkgs#cage` (`0.3.1`) + `nixos/modules/services/display-managers/{greetd,regreet}.nix` + `stylix/modules/regreet/nixos.nix`
    - `nixpkgs#greetd` -> `0.10.3`, `broken = false`; `nixpkgs#regreet` -> `0.5.0`, `broken = false`; `nixpkgs#cage` -> `0.3.1`, `broken = false`.
    - Confirmed NixOS module options `cageArgs`, `extraCss` (supports path/storePath/text), and default `dbus-run-session cage ... -- regreet`.
    - Inspected `stylix/modules/regreet/nixos.nix`: wires `adw-gtk3`, `extraCss`, `application_prefer_dark_theme`, `background.{path,fit}`, `font`, `cursorTheme`, and `iconTheme`.
  - **Advantage over stock default**: Minimal Wayland GTK3 greeter with full visual parity (theme, font, cursor, icon, wallpaper) using only stock `nixpkgs`, much lighter than GDM/SDDM.
  - **Caveats**: Stylix warns if `services.greetd.settings.default_session.command` is customized; `regreet` `background.fit` only maps `fill`/`fit`/`stretch` (`Cover`/`Contain`/`Fill`, else `null`).

- **[Terminal emulator & multiplexer] `kmscon`**
  - **Source**: Stock `nixpkgs#kmscon` (`10.1.3`, `MIT` / `LGPL-2.1-or-later` / `OFL-1.1`, `https://github.com/kmscon/kmscon/archive/refs/tags/v10.1.3.tar.gz`) + `nixos/modules/services/ttys/kmscon.nix` + `stylix/modules/kmscon/nixos.nix`
    - `nix eval --no-write-lock-file --json nixpkgs#kmscon` -> `kmscon-10.1.3`, `broken = false`.
    - `buildInputs`: `glu`, `libglvnd`, `libdrm`, `libtsm`, `libxkbcommon`, `freetype`, `fontconfig`, `zlib`, `pango`, `systemd-minimal-libs`, `mesa-libgbm`, `seatd`, `dbus`, `check`, `bash-interactive`.
    - Built-in NixOS module exposes `services.kmscon.{enable,package,useXkbConfig,config,extraOptions}` with `hwaccel` and `libseat` options (legacy `autologinUser`/`fonts`/`extraConfig` removed).
    - Inspected `stylix/modules/kmscon/nixos.nix`: configures `font-name`, `font-size`, and full custom RGB 16-color palette via `services.kmscon.config`.
  - **Advantage over stock default**: Replaces legacy kernel VGA/fbcon VT with a userspace KMS/DRM console supporting TrueType monospace fonts, hardware acceleration, and full RGB palette parity from stock `nixpkgs` (zero extra flake inputs).

- **[Status bar, notification daemon, application launcher, OSD] `Noctalia v5 (programs.noctalia)` Stylix HM target**
  - **Source**: `github:nix-community/stylix` (`modules/noctalia/hm.nix`, rev `f65f62832a895a0c7afa81181a163d285aaf3e0f`, `2026-12-26`); core `noctalia` `5.8.0` already verified above.
    - Inspected `modules/noctalia/hm.nix`: maps `colors.withHashtag` into `programs.noctalia.customPalettes.stylix.dark` (including full `terminal.normal`/`bright` ANSI colors), sets `settings.theme.{source,custom_palette,mode}`, `dock`/`notification`/`osd` `background_opacity`, `shell.font_family`, and `wallpaper.default.path`.
  - **Advantage over stock default**: Connects Stylix's single-source-of-truth base16 palette, fonts, opacity, and wallpaper directly to Noctalia v5 without manual palette duplication.
  - **Caveat**: `modules/noctalia/hm.nix` always writes the palette under `customPalettes.stylix.dark` (no `.light` key emitted even when `polarity == "light"`).

- **[Status bar, notification daemon, application launcher, OSD] `Wayle` (`services.wayle`)**
  - **Source**: Stock `nixpkgs#wayle` (`0.7.1`, `MIT`, `https://github.com/wayle-rs/wayle/archive/refs/tags/v0.7.1.tar.gz`) + `stylix/modules/wayle/hm.nix`
    - `nix eval --no-write-lock-file --json nixpkgs#wayle` -> `wayle-0.7.1`, `MIT`, `broken = false`.
    - `buildInputs`: `gtk4-layer-shell`, `gtksourceview`, `libxkbcommon`, `pixman`, `sqlite`, `systemd-minimal-libs`, `fftw-double`, `libpulseaudio`, `pipewire` (native GTK4/Rust, no Qt or Electron).
    - Upstream `github:wayle-rs/wayle` (`e4a1e0d62cc16984439e4cb5b4634589a4619222`) has no `flake.nix`; stock `nixpkgs` is the clean install path.
    - Inspected `stylix/modules/wayle/hm.nix`: maps `font-sans`, `font-mono`, `styling.palette`, and `bar.background-opacity`.
  - **Advantage over stock default**: Modern Rust/GTK4 Wayland shell/bar with structured palette/font/opacity options purely from stock `nixpkgs`.
  - **Caveats**: No NixOS module under `nixos/modules/programs/wayland/` (HM `services.wayle` only); overlaps with more mature zero-Qt/GTK `noctalia` (`5.8.0`).

- **[Flake / entry-point architecture & modular directory layout] `firn` tag-based composition & `domainIndependence` check pattern**
  - **Source**: `github:tompassarelli/firn` (rev `49b4a3b68a5c49f6c88fbed932f002d83c8cdda8`, `lastModified: 2026-12-26 01:55:20 UTC`, actively maintained)
    - Inspected `config/module-metadata.nix`: merges per-module `metadata.json` (`tags`, `optIn`, `overrides`, `supports`, `flakeInputs`) with safe defaults.
    - Inspected `config/tags.nix`: implements `myConfig.tags` (`platform`, `enables`, `disables`, `turnsOn`, `turnsOff`, `adds`, `drops`) with assertions blocking undeclared tags, unknown modules, invalid opt-ins, unsupported platforms, and conflicting tag override values.
    - Inspected `flake.nix:614-629`: evaluates `domainIndependence` comparing `baselineWorld.boot.config.system.build.toplevel.drvPath` vs `toggledWorld` to prove environment/app changes never alter the boot derivation.
  - **Advantage over stock default**: Eliminates ad-hoc per-host module import lists and catches cross-domain coupling and override collisions at evaluation time before rebuild.
  - **Caveat**: Adopt as an architectural **pattern** only — do not pull `firn` as a flake input (it carries 18 inputs and pins `nixos-26.05`).

- **[Nix implementation, build/diff tooling, and code quality toolchain] `tix` (Nix static type checker)**
  - **Source**: Stock `nixpkgs#tix` (`0-unstable-2026-08-31`, `MIT`, `https://github.com/JRMurr/tix`) & upstream flake `github:JRMurr/tix`
  - **Upstream recency**: rev `dc1325b13600a978c5bd357ba7e512716dcfbda4` (`2026-12-21 05:37:00 UTC`, actively maintained)
    - `nix eval --no-write-lock-file --json nixpkgs#tix` -> `tix-0-unstable-2026-08-31`, `MIT`, `broken = false`, `mainProgram = "tix"`, description `"Nix type checker/lsp"` (src rev `ccb804fa81e457e3ab4b528a6c7a7cded6addd42`).
    - Companion devShell tools confirmed in stock `nixpkgs`: `statix` (`0.6.0-unstable-2026-12-22`, `MIT`), `deadnix` (`1.3.2`, `GPL-3.0-only`), `nixfmt-tree` (`2.6.0`, `MIT`).
    - `github:JRMurr/tix#packages.x86_64-linux` exports `["default","docs","nixpkgs-test","nvim-plugin","rust-bin","stub-e2e-report","stubs","tix-bombadil","tix-code","tix-code-dev","tix-code-release","tixc","with-stubs"]`.
  - **Advantage over stock default**: Adds static type checking and LSP diagnostics for Nix beyond syntax/lint checks (`statix`/`deadnix`/`nixfmt`).
  - **Caveat**: Upstream flake pulls 8+ inputs (`crane`, `flake-compat`, `flake-utils`, `home-manager`, `iets`, `nargs`, `nixpkgs`, `rust-overlay`, `systems`); prefer stock `nixpkgs#tix` for zero extra flake inputs unless post-`2026-08-31` features are needed.

- **[Secrets management & declarative state/persistence] `sops-nix + betterleaks`**
  - **Source**: `github:Mic92/sops-nix` + stock `nixpkgs#sops` (`3.13.3`) + stock `nixpkgs#betterleaks` (`1.10.1`)
  - **Upstream recency**: `sops-nix` rev `031cadb3ecf121a36c6808fd920bc7475e4215e7` (`2026-12-08 04:27:05 UTC`, actively maintained)
    - `nix flake metadata --no-write-lock-file --json github:Mic92/sops-nix` -> exit `0`, single input (`nixpkgs` on `nixpkgs-unstable`).
    - `nixosModules` -> `["default","sops"]`; `homeManagerModules` -> `["default","sops"]`.
    - `nixpkgs#sops` -> `3.13.3`, `MPL-2.0`, `broken = false`.
    - `nixpkgs#betterleaks` -> `1.10.1`, `MIT`, `broken = false`, `mainProgram = "betterleaks"`, description `"Scan code for secrets"`, `https://github.com/betterleaks/betterleaks`.
  - **Advantage over stock default**: Declarative runtime secret decryption (YAML/JSON/dotenv/binary, multi-recipient) paired with a pure-nixpkgs secret scanner for pre-commit/CI.
  - **Caveats**: `sops-nix`'s `flake.nix` sets `nixConfig.extra-substituters = [ "https://cache.thalheim.io" ]` (emits untrusted flake config warning unless rejected/accepted). Overlaps with already-verified `agenix` (`ryantm/agenix`) — pick one secrets manager during architecture selection.

- **[Disk partitioning, filesystem, bootloader, secure boot, initrd] `disko + systemd-boot (memtest86)`**
  - **Source**: `github:nix-community/disko` + stock `nixpkgs` (`nixos/modules/system/boot/loader/systemd-boot/systemd-boot.nix`, `nixpkgs#memtest86plus`)
  - **Upstream recency**: `disko` rev `2e99380b326b8007a24c3ab27551a9de8c652e1c` (`2026-12-22 14:29:40 UTC`, actively maintained)
    - `nix flake metadata --no-write-lock-file --json github:nix-community/disko` -> exit `0`, single input (`nixpkgs` on `nixpkgs-unstable`).
    - `nixosModules` -> `["default","disko"]`; `flakeModules` -> `["default","disko"]`; `packages.x86_64-linux` -> `["create-release","default","disko","disko-doc","disko-install"]`.
    - `systemd-boot.nix:298-312,602-621` confirms `boot.loader.systemd-boot.memtest86.{enable,sortKey}` copies `pkgs.memtest86plus.efi` (`memtest86+-9.00`, `GPL-2.0-only`, `broken = false`).
  - **Advantage over stock default**: Eliminates manual/imperative partitioning scripts for reproducible installs and adds a built-in UEFI memory-test boot entry from stock `nixpkgs`.
  - **Caveat**: `nvme_core.default_ps_max_latency_us=0` is hardware-dependent (disables NVMe APST deep sleep); only enable if needed for affected drives.

- **[Kernel, CPU/I/O schedulers, memory/swap, power management] `zramSwap (zstd, 50%) + swapfile fallback + vm sysctl tuning`**
  - **Source**: Stock `nixpkgs` (`nixos/modules/config/zram.nix`, zero extra flake inputs)
    - Inspected `nixos/modules/config/zram.nix`: already defaults to `algorithm = "zstd"`, `memoryPercent = 50`, `priority = 5`, backed by `services.zram-generator.enable = true`.
  - **Advantage over stock default**: Enables fast compressed in-RAM swap ahead of a priority-0 disk swapfile fallback with standard Linux VM sysctl tuning (`vm.page-cluster = 0`, `vm.watermark_boost_factor = 0`, `vm.watermark_scale_factor = 125`, `vm.dirty_bytes`/`vm.dirty_background_bytes` caps) — avoids UI stalls under memory pressure with zero extra dependencies.

- **[Audio subsystem, media routing, GPU & hardware acceleration] `PipeWire with restartIfChanged = false`**
  - **Source**: Stock `nixpkgs` (`pipewire-1.6.12`, `wireplumber-0.5.21`, `nixos/lib/systemd-lib.nix`, `pkgs/by-name/sw/switch-to-configuration-ng/src/main.rs`)
    - `pipewire.nix:400-420` and `wireplumber.nix:319-335` ship `systemd.user.services.{pipewire,pipewire-pulse,wireplumber}` via `systemd.packages` without disabling `restartIfChanged`.
    - `systemd-lib.nix:795` emits `X-RestartIfChanged=false` when `restartIfChanged = false` (same pattern used by `nixos/modules/programs/wayland/niri.nix:54`).
    - `switch-to-configuration-ng/src/main.rs:738,993` explicitly checks `X-RestartIfChanged` and skips restarting units set to `false`.
  - **Advantage over stock default**: Prevents `nixos-rebuild switch` from tearing down active audio graphs and breaking Wine/Proton/media streams mid-session.
  - **Caveats**: Pair with `enableDefaultPath = false` on overridden packaged user units (per `niri.nix:59`) so NixOS doesn't clobber the user manager's `PATH`; PipeWire/WirePlumber upgrades wait until logout or manual restart.

- **[System security, sandboxing, service hardening] `nexus-hardening` pattern (WG-only sshd, resolved LLMNR/mDNS off, earlyoom, store-path validated deploy)**
  - **Source**: Pattern from `github:tompassarelli/firn` (`modules/nexus-hardening/default.nix`, rev `49b4a3b68a5c49f6c88fbed932f002d83c8cdda8`, `2026-12-26 01:55:20 UTC`) implemented purely with stock `nixpkgs` options (do not import `firn` as a flake input).
    - `nixpkgs#earlyoom` -> `1.9.0`, `MIT`, `broken = false`; NixOS module `nixos/modules/services/system/earlyoom.nix`.
    - `nixos/modules/system/boot/resolved.nix:51,63-65,86` confirms `services.resolved.settings.Resolve.{LLMNR,MulticastDNS}` (legacy `llmnr` renamed to `settings.Resolve.LLMNR`).
    - Inspected `nexus-deploy@` script: validates `^/nix/store/[a-z0-9]{32}-nixos-system-[A-Za-z0-9._+-]+$`, verifies `nix-store --check-validity "$top"` and `-x "$top/bin/switch-to-configuration"`, and compares `readlink /run/booted-system/{initrd,kernel,kernel-modules}` vs built to select `switch` vs `boot`.
  - **Advantage over stock default**: Reduces LAN discovery/SSH attack surface, prevents hard OOM freezes, and blocks arbitrary path execution during remote closure activation using zero extra flake inputs.
  - **Caveat**: Server-oriented profile — cherry-pick hardening primitives only; do not blindly copy `users.allowNoPasswordLogin = true`, `allowReboot = true`, `net.ipv4.ip_nonlocal_bind = 1`, or hardcoded `wg-nexus`/`10.77.0.1` values onto a workstation.

- **[Status bar, notification daemon, application launcher, OSD] `Walker + Elephant` (`abenz1267/walker`)**
  - **Source**: Stock `nixpkgs#walker` (`2.17.2`) + `nixpkgs#elephant` (`2.22.0`) & upstream flake `github:abenz1267/walker` (`GPL-3.0-only`)
  - **Upstream recency**: `walker` rev `a515085fd39fae80acc086c8fbfd9b7771a9a11d` (`2026-10-08 06:45:24 UTC`, `Cargo.toml` version `2.17.2` matches local `nixpkgs`); `elephant` rev `a35b3b54ae8bfddaa3bae82d1409cf2d6dfebf3b` (`2026-09-29 07:30:37 UTC`).
    - `nixpkgs#walker` -> `2.17.2`, `GPL-3.0-only`, `broken = false`, `mainProgram = "walker"`.
    - `nixpkgs#elephant` -> `2.22.0`, `GPL-3.0-only`, `broken = false`, `mainProgram = "elephant"`; stock `nixpkgs` provides `nixos/modules/services/misc/elephant.nix` (`services.elephant`).
    - Upstream `github:abenz1267/walker` has clean minimal inputs (`nixpkgs`, `systems`, `elephant` following both) and exports `packages.{default,walker}`, `nixosModules.default`, `homeManagerModules.default`.
  - **Advantage over stock default**: Fast Wayland launcher service backed by Elephant's modular data provider daemon (`calc`/windows/dmenu/apps) — no stock equivalent in NixOS.
    - `nixpkgs#walker.buildInputs` pulls GTK4 + GStreamer (`gtk4`, `gtk4-layer-shell`, `poppler-glib`, `gstreamer`, `gst-plugins-base`, `gst-plugins-good`, `gst-libav`).
    - Upstream `flake.nix` sets `nixConfig.extra-substituters = ["https://walker-git.cachix.org"]` (untrusted flake config warning unless accepted/rejected).
    - Overlaps with verified `noctalia` (`5.8.0`, zero Qt/GTK deps) and `vicinae` (`0.31.2`, Qt).

- **[Status bar, notification daemon, application launcher, OSD] `Quickshell + generated StylixColors.qml bridge`**
  - **Source**: Pattern from `github:tompassarelli/firn` (`modules/quickshell/default.nix`, rev `49b4a3b68a5c49f6c88fbed932f002d83c8cdda8`, `2026-12-26`) on top of already-verified `nixpkgs#quickshell` (`0.3.2`) + `stylix`.
    - Inspected `modules/quickshell/default.nix`: generates `xdg.configFile."quickshell/StylixColors.qml".text` directly from `config.lib.stylix.colors` (`base00`-`base0F` + `monoFont`), enabling QML shells to consume Stylix's single-source-of-truth palette while optionally using `mkOutOfStoreSymlink` for rapid QML iteration.
  - **Advantage over stock default**: Avoids duplicating hex colors between Stylix and custom Quickshell QML files.
    - Do not copy `firn`'s hardcoded `${config.home.homeDirectory}/code/nixos-config/dotfiles/...` path (breaks reproducibility on other hosts), `inputs.quickshell` (prefer stock `nixpkgs#quickshell`), or `users.users.${username}.extraGroups = [ "input" ]` (unnecessarily broad raw-input device permission).
    - Unneeded if choosing turnkey `noctalia` (`5.8.0`).

- **[Typography stack] `CommitMono + iA Writer Quattro S`**
  - **Source**: Stock `nixpkgs#commit-mono` (`1.143`) + `nixpkgs#ia-writer-quattro` (`0-unstable-2023-06-16`) — zero extra flake inputs.
    - `nixpkgs#commit-mono` -> `1.143`, `OFL-1.1`, `broken = false`, `https://commitmono.com/`.
    - `nixpkgs#ia-writer-quattro` -> `0-unstable-2023-06-16`, `OFL-1.1`, `broken = false`, `https://github.com/iaolo/iA-Fonts` (completed upstream font release).
  - **Advantage over stock default**: Clean geometric coding monospace paired with readable editorial serif, both `OFL-1.1` from stock `nixpkgs`. Pair with a modern UI sans-serif + color emoji font (e.g. verified `Atkinson Hyperlegible` + `Noto Color Emoji`) rather than `dejavu_fonts`.

- **[Display protocol, compositor, multi-monitor layout] `wl-gammarelay-rs` (D-Bus user service)**
  - **Source**: Stock `nixpkgs#wl-gammarelay-rs` (`1.0.1`, `GPL-3.0-or-later`, `https://github.com/MaxVerevkin/wl-gammarelay-rs`) — zero extra flake inputs.
    - `nixpkgs#wl-gammarelay-rs` -> `1.0.1`, `GPL-3.0-or-later`, `broken = false`, `mainProgram = "wl-gammarelay-rs"`, `src = https://github.com/MaxVerevkin/wl-gammarelay-rs/archive/refs/tags/v1.0.1.tar.gz` (latest upstream release).
    - `buildInputs = []` (minimal Rust Wayland daemon with no Qt/GTK closure).
  - **Advantage over stock default**: Stock NixOS has no built-in D-Bus-controllable flicker-free Wayland color temperature/gamma/brightness daemon; `wl-gammarelay-rs` enables runtime adjustments over D-Bus without restarting a daemon like `wlsunset`/`gammastep`.
  - **Caveat**: No bundled NixOS module (wire as a `Type = "dbus"` user unit tied to `graphical-session.target`/compositor). Redundant if `noctalia`'s built-in night light is used.

- **[Privilege escalation & core system utilities] `Kanata + Glide` touchpad-motion daemon**
  - **Source**: Stock `nixpkgs#kanata` (`1.12.0`, `LGPL-3.0-only`) + `github:tompassarelli/glide` (`MIT`)
  - **Upstream recency**: `glide` rev `34f7428b9b99bf31e58e91c80127defd4e13b71a` (`2026-11-14 13:34:09 UTC`, actively maintained); `kanata` `1.12.0` (`https://github.com/jtroo/kanata/archive/v1.12.0.tar.gz`).
    - `nixpkgs#kanata` -> `1.12.0`, `LGPL-3.0-only`, `broken = false`, `nixos/modules/services/hardware/kanata.nix` (includes native `port` option for TCP server).
    - `github:tompassarelli/glide` exports `packages.x86_64-linux.default` (`rustPlatform.buildRustPackage` with `Cargo.lock`; `rust-overlay` is devShell-only) and `nixosModules.default`. Zero-grab read-only evdev listener with minimal deps (`evdev`, `anyhow`, `clap`, `log`, `env_logger`, `serde`, `serde_json`).
  - **Advantage over stock default**: Stock NixOS has no OS-level programmable keyboard layer daemon or touchpad-activated layer trigger. `kanata` works across Wayland/TTYs, and `glide` triggers virtual keys over TCP on sustained intentional motion (~112ms streak) without grabbing the touchpad.
    - `glide`'s `nixosModules.default` hardcodes default `device = "/dev/input/by-path/platform-AMDI0010:03-event-mouse"`, hardcodes `kanata-main.service`, uses deprecated `pkgs.system`, joins `ExecStart` with spaces (`lib.concatStringsSep`), and adds `SupplementaryGroups = [ "input" ]`.
    - `glide`'s `flake.lock` pins `nixpkgs` from `2026-03-16` (`5b2c2d84...`) — set `inputs.nixpkgs.follows = "nixpkgs"`, override `device`, or define a cleaner local systemd unit using `glide.packages.<system>.default`.

- **[Interactive shell, prompt, completions] `Fish + Starship + Atuin`**
  - **Source**: Stock `nixpkgs#fish` (`4.10.0`), `nixpkgs#starship` (`1.28.1`), `nixpkgs#atuin` (`18.28.0`) — zero extra flake inputs.
    - `nixpkgs#fish` -> `4.10.0`, `GPL-2.0-only`, `broken = false`, `nixos/modules/programs/fish.nix`.
    - `nixpkgs#starship` -> `1.28.1`, `ISC`, `broken = false`, `nixos/modules/programs/starship.nix`.
    - `nixpkgs#atuin` -> `18.28.0`, `MIT`, `broken = false`, `nixos/modules/services/misc/atuin.nix`.
  - **Advantage over stock default**: Replaces plain `bash` + `$PS1` + flat `.bash_history` with fast autosuggestions/completions (`fish`), minimal cross-shell prompt (`starship`), and SQLite-backed fuzzy searchable command history with optional encrypted sync (`atuin`).
  - **Caveat**: `fish` is non-POSIX — keep `bash` as system login shell or guard interactive launch so POSIX scripts stay compatible.

- **[Core CLI replacements] `Yazi` (`yy` shell wrapper)**
  - **Source**: Stock `nixpkgs#yazi` (`26.9.1`, `MIT`, `https://github.com/sxyazi/yazi`) — zero extra flake inputs.
    - `nixpkgs#yazi` -> `26.9.1`, `MIT`, `broken = false`, `mainProgram = "yazi"`, `buildInputs = []`.
    - Stock `nixpkgs` ships `nixos/modules/programs/yazi.nix` with declarative `settings.{yazi,theme,keymap,vfs}`, `initLua`, `plugins`, and `flavors`.
  - **Advantage over stock default**: Modern async Rust terminal file manager with declarative TOML config, Lua plugin support, and cwd-tracking `yy` shell wrapper — no stock equivalent in NixOS.

- **[Cross-toolkit visual parity] `GTK4 @media (prefers-color-scheme)` live switching + `dconf` hook (pattern)**
  - **Source**: Pattern extracted from `github:i-am-logger/vogix` (`nix/modules/applications/gtk-4.0.nix`, `nix/modules/lib/toolkit-palette.nix`, rev `4a8fc91fd9ae1bae581af6ffdd85fa4af9553c3c`) — zero extra flake inputs (do NOT import `vogix`).
    - `nixpkgs#gtk4.version` -> `"4.24.1"` (exceeds the GTK `4.20` threshold that added `@media (prefers-color-scheme)` + `GtkCssProvider:prefers-color-scheme` and `GtkSettings:gtk-interface-color-scheme`).
    - `nixpkgs#libadwaita.version` -> `"1.10.0"` (exceeds `1.6` required for `:root` CSS custom properties like `--window-bg-color`).
    - Confirmed upstream GTK 4.20 docs support `@media (prefers-color-scheme: dark|light)` directly in `gtk.css`, reloading stylesheets live when the preference changes.
  - **Advantage over stock default**: Enables daemon-free, live light/dark polarity switching for open GTK4/libadwaita windows via a single CSS file + `dconf` `/org/gnome/desktop/interface/color-scheme` toggle (stock NixOS/HM requires rebuilds or manual reloads).
  - **Caveat**: Pure CSS pattern only — adopt the technique with our chosen palette engine (`noctalia`/`matugen`/`stylix`); switching to a *different* palette still requires new windows (or a `dconf` flip trigger).

- **[Cross-toolkit visual parity] `qt5ct`/`qt6ct` custom `QPalette` Fusion scheme (pattern)**
  - **Source**: Pattern extracted from `github:i-am-logger/vogix` (`nix/modules/applications/qt6ct.nix`, `nix/modules/lib/toolkit-palette.nix`, rev `4a8fc91fd9ae1bae581af6ffdd85fa4af9553c3c`) — zero extra flake inputs (do NOT import `vogix`).
    - `nixpkgs#qt6Packages.qt6ct.version` -> `"0.11"`; `nixpkgs#libsForQt5.qt5ct.version` -> `"1.9"`; `nixpkgs#qt6.qtbase.version` -> `"6.12.1"`.
    - Inspected `toolkit-palette.nix`: generates standard 21-role `#AARRGGBB` `QPalette` INI sections (`active_colors`, `inactive_colors`, `disabled_colors` with distinct muted `disabled_colors`) consumed by `qt.platformTheme.name = "qtct"` + Fusion style.
  - **Advantage over stock default**: Zero-SVG-overhead Qt5/Qt6 theming purely from stock `nixpkgs`, lighter and simpler than Kvantum themes.
  - **Caveat**: Qt reads `qt5ct`/`qt6ct` palettes at app startup (no live reload for already-open windows). Compare with `qtengine` (`kossLAN/qtengine`) and `plasma-integration` still in `CANDIDATES.md` before final selection.

- **[Cross-toolkit visual parity] Runtime OSC 4/10/11 terminal palette injection (pattern)**
  - **Source**: Pattern extracted from `github:i-am-logger/vogix` (`docs/architecture.md:136-139`, rev `4a8fc91fd9ae1bae581af6ffdd85fa4af9553c3c`) — zero extra flake inputs, zero daemons.
  - **Local verification**: Interactive shells read one generated `console/palette` file and emit standard ANSI OSC 4/10/11 escape sequences directly without spawning a background process on login.
  - **Advantage over stock default**: Eliminates per-login daemon overhead and covers any terminal emulator supporting OSC 4/10/11 (Ghostty, Foot, Alacritty, Kitty, WezTerm, etc.) with a single file.
  - **Caveat**: Only affects newly started interactive shells unless combined with broadcasting to `/dev/pts/[0-9]*` (or terminal-native config reload); `vogix` only documents bash/zsh, so `fish` users need a fish-native snippet.

- **[Unified theming engine & single-source-of-truth color palette] Noctalia built-in template engine & palette sources**
  - **Source**: `github:noctalia-dev/noctalia` (`assets/templates/builtin.toml`, rev `75567806512148785942533c525e9a6f11d6ee3b`, `2026-12-26`, `MIT`/`Apache-2.0`) / stock `nixpkgs#noctalia` (`5.8.0`).
  - **Local verification**:
    - Confirmed all 21 `[templates.*]` entries in `assets/templates/builtin.toml`: `alacritty`, `btop`, `cava`, `emacs`, `foot`, `ghostty`, `gtk3`, `gtk4`, `helix`, `hyprland`, `kcolorscheme`, `kitty`, `labwc`, `luciole`, `mango`, `niri`, `qt`, `scroll`, `sway`, `umbriel`, `wezterm`.
    - Confirmed matching per-app `post_hook`/`undo_hook` shell scripts (e.g. `gtk/apply.sh {{ mode }}`, `gtk/undo-gtk{3,4}.sh`, `kde/undo.sh`, `alacritty/apply.sh`) and `assets/firefox_theme/css`.
  - **Advantage over stock default**: Delivers live multi-toolkit runtime theming (including reversible `undo_hook` cleanup) inside the already-verified `noctalia` binary with zero extra flake inputs and no NixOS rebuild per theme switch.

- **[User-space configuration & wrapped-packages strategy] Hjem (`feel-co/hjem`)**
  - **Source**: `github:feel-co/hjem` (`MPL-2.0`, not present in stock `nixpkgs`)
  - **Upstream recency**: rev `30de372598c69d4e9e60d8dc475b94ade5374f6d` (`2026-12-22`, actively maintained).
    - `nix flake metadata --no-write-lock-file --json github:feel-co/hjem` -> exit `0`, single input (`nixpkgs` on `nixos-unstable`, store path `/nix/store/ywrmynvr3af4vcnn2vrwb5m96zh1wfda-source`).
    - `nix eval --no-write-lock-file --json github:feel-co/hjem#nixosModules --apply builtins.attrNames` -> `["default","hjem","hjem-lib"]`.
    - `nix eval --no-write-lock-file --json github:feel-co/hjem#packages.x86_64-linux --apply builtins.attrNames` -> `["docs-html","docs-json","docs-man","hjem"]`.
    - `modules/nixos/` contains clean minimal modules (`base.nix`, `dbus.nix`, `default.nix`, `systemd.nix`).
    - `nixpkgs#hjem` does not exist in `flake:nixpkgs`.
  - **Advantage over stock default**: Minimal, fast-evaluating multi-tenant `$HOME`/XDG file manager directly inside NixOS without Home Manager's large per-program module ecosystem; natively supported by verified `noctalia` (`hjemModules.default`).
  - **Caveat**: No native `stylix` Hjem module and no giant app-module catalog; use `inputs.nixpkgs.follows = "nixpkgs"`.

- **[User-space configuration & wrapped-packages strategy] Noctalia `extraPackages` wrapper + build-time config validation**
  - **Source**: `github:noctalia-dev/noctalia` (`nix/home-module.nix`, rev `75567806512148785942533c525e9a6f11d6ee3b`, `2026-12-26`).
    - Inspected `nix/home-module.nix:12-25`: wraps `cfg.package` with `pkgs.symlinkJoin` + `pkgs.makeWrapper` (`--prefix PATH : ${lib.makeBinPath cfg.extraPackages}`) without rebuilding Noctalia from source, guarded by an assertion requiring `cfg.package != null`.
    - Inspected `nix/home-module.nix:165-171`: `checkConfig` (`default = true`; renamed from `validateConfig` via `lib.mkRenamedOptionModule`) executes `${lib.getExe finalPackage} config validate ${rawConfig}` inside `pkgs.runCommand "noctalia-config.toml"` at build time.
  - **Advantage over stock default**: Prevents broken TOML/schema configs from reaching activation and allows adding plugin helper binaries to `PATH` with zero rebuild cost and zero extra flake inputs.

- **[Display protocol, compositor, multi-monitor layout] Umbriel (`noctalia-dev/umbriel`)**
  - **Source**: Stock `nixpkgs#umbriel` (`1.1.0`, `MIT`, `broken = false`) + `nixpkgs#xdg-desktop-portal-umbriel` (`1.1.0`, `broken = false`) & `github:noctalia-dev/umbriel` (rev `2c892bb8aaa3963b1446d2fe74d066c5259e9223`, `2026-12-26 20:46:19 UTC`)
    - `nixpkgs` ships `nixos/modules/programs/wayland/umbriel.nix` (`programs.umbriel.{enable,package,portalPackage}` with `restartIfChanged = false`, `enableDefaultPath = false`, `xdg.portal`).
    - `nixpkgs#umbriel.buildInputs` confirms **zero Qt and zero GTK dependencies**: `wayland`, `wayland-protocols`, `wlroots`, `libxkbcommon`, `libinput`, `libei`, `systemd`, `libdisplay-info`, `pixman`, `tomlplusplus`, `libglvnd`, `nlohmann_json`, `libdrm`, `mesa-libgbm`, `libxcb`, `libxcb-wm`, `lcms2`, `jemalloc`, `cairo`, `pango`.
    - Upstream flake exports `overlays.default`, `packages.{default,xdg-desktop-portal-umbriel}`, `nixosModules.default`, `homeModules.default`, `hjemModules.default` (2 inputs: `nixpkgs`, `xdg-desktop-portal-umbriel`).
  - **Advantage over stock default**: Native wlroots compositor from the Noctalia ecosystem with unified `umbriel.service` integration, built-in Noctalia template target, and zero Qt/GTK closure bloat.
  - **Caveat**: Upstream `nix/nixos-module.nix` disables `nixpkgs`'s `programs/wayland/umbriel.nix`, adds `pkgs.tomlplusplus` to `environment.systemPackages`, and adds `pkgs.xdg-desktop-portal-gtk` to `extraPortals`. Prefer stock `nixpkgs` unless tracking pre-release Umbriel.

- **[Essential GUI apps] Luciole (`noctalia-dev/luciole`)**
  - **Source**: Stock `nixpkgs#luciole` (`1.3.0`, `MIT`, `broken = false`) & `github:noctalia-dev/luciole` (rev `c719bd8dcf5864f22b6d41f3c4327ea5089d34e3`, `2026-12-26 16:19:37 UTC`)
    - `nixpkgs#luciole.buildInputs` confirms **zero Qt and zero GTK dependencies**: `wayland`, `wayland-protocols`, `libglvnd`, `libxkbcommon`, `freetype`, `fontconfig`, `cairo`, `glib`, `curl`, `libxml2`, `pango`, `harfbuzz`, `libpng-apng`, `libarchive`, `xz`, `acl`, `libwebp`, `gdk-pixbuf`, `librsvg`, `stb`, `nlohmann_json`, `tomlplusplus`, `glib-networking`, `gsettings-desktop-schemas`, `shared-mime-info`.
    - Upstream flake has a single input (`nixpkgs`), exports `overlays.default`, `packages.default`, `apps.default`, `checks.{package,module-config,headless-cli}`, `nixosModules.default`, `homeModules.default`, `hjemModules.default`.
    - No bundled NixOS module under stock `nixpkgs/nixos/modules/programs/wayland/`.
  - **Advantage over stock default**: Native Wayland file manager using Noctalia rendering/controls with built-in Noctalia theme template support and zero Qt/GTK toolkit bloat.
  - **Caveat**: Flake `nix/nixos-module.nix` is an 18-line wrapper adding `cfg.package` to `environment.systemPackages`; use stock `nixpkgs#luciole` directly if no HM/Hjem config module is needed.

- **[User-space configuration & wrapped-packages strategy] `smfh` (Sleek Manifest File Handler)**
  - **Source**: Stock `nixpkgs#smfh` (`1.7.1`, `AGPL-3.0-only`, `broken = false`, `buildInputs = []`) & `github:feel-co/smfh` (rev `e40aca6786fe5d3ceb3bf9eb736968c819ca9acd`, `2026-12-17 00:19:16 UTC`)
    - Rust 2024 workspace (`Cargo.toml` v`1.7.1`) using `blake3` SIMD content verification and `version = 3` JSON manifests (`copy`, `symlink`, `modify`, `directory`, `delete`, `clobber_by_default = false`).
    - Confirmed embedded directly in verified `feel-co/hjem` (`cli/Cargo.toml:21`: `smfh-core = "1.7.1"`, `cli/crates/hjem-core/src/lib.rs:33`) and tested as external linker `pkgs.smfh` in `tests/nixos/linker.nix`.
  - **Advantage over stock default**: Fast atomic Rust manifest linker with content verification replacing brittle `systemd-tmpfiles` rules and slow bash activation scripts.
  - **Caveat**: `AGPL-3.0-only` license; prefer stock `nixpkgs#smfh` or Hjem's bundled `smfh-core` (upstream flake pins `nixos-26.11` and `nix-systems`).

- **[User-space configuration & wrapped-packages strategy] Hjem XDG/D-Bus wiring & safe `clobberFiles` guard**
  - **Source**: `github:feel-co/hjem` (rev `30de372598c69d4e9e60d8dc475b94ade5374f6d`, `2026-12-22 03:08:44 UTC`, `MPL-2.0`)
    - `modules/nixos/base.nix`: merges `user.files` and `user.xdg.{cache,config,data,state}.files` into a `version = 3` JSON manifest validated at build time via `cue vet -c manifest/v3.cue`.
    - `modules/nixos/dbus.nix`: `dbus.packages` links `$pkg/share/dbus-1/services/*` into `xdg.data.files."dbus-1/services/<name>"`.
    - `modules/common/top-level.nix:30-32`: `clobberByDefault` defaults to `false`; per-user `clobberFiles` (`modules/common/user.nix:63`) and per-file `clobber` override it.
    - `modules/common/user.nix`: exposes `packages`, `xdg.*` env-var overrides, and `xdg.mime-apps` (`mimeapps.list`) generation.
    - `modules/nixos/base.nix:143-155`: `hjem.linker = null` provides a clean `systemd.user.tmpfiles.users` (`L` / `L+`) fallback.
  - **Advantage over stock default**: Protects unmanaged dotfiles by default while providing declarative XDG, D-Bus service, and `mimeapps.list` wiring with build-time CUE manifest validation.
  - **Caveat**: Applicable only if adopting `Hjem` over Home Manager.

- **[User-space configuration & wrapped-packages strategy] `hjem-rum` (`snugnug/hjem-rum`)**
  - **Source**: `github:snugnug/hjem-rum` (rev `6f21464228a7d1a7349424b6878f5cb85cc6d3c8`, `2026-11-30 18:25:07 UTC`, not in stock `nixpkgs`)
    - Two flake inputs (`nixpkgs`, `hjem` with `inputs.nixpkgs.follows = "nixpkgs"`).
    - Exports `hjemModules.{hjem-rum,default}`, `lib`, `packages.docs`, `checks`, `formatter`.
    - Contains 41 module files under `modules/collection/` (`37` `programs/*.nix`, `2` `desktops/*.nix` (`hyprland`, `niri`), `1` `misc/gtk.nix`, `1` `environment/warning.nix`).
  - **Advantage over stock default**: Decoupled opt-in per-program modules plugging into `hjem.extraModules`, keeping base Hjem evaluation lean while adding HM-style options only for selected apps.
  - **Caveat**: Flake's `flake.lock` pins older `hjem` (`8408642a`, `2026-10-30`) — set `inputs.hjem.follows = "hjem"` and `inputs.nixpkgs.follows = "nixpkgs"`. Applicable only if adopting `Hjem`.

- **[User-space configuration & wrapped-packages strategy] `hjem-impure` (`Rexcrazy804/hjem-impure`)**
  - **Source**: `github:Rexcrazy804/hjem-impure` (rev `9f54caff3b90d48e710dbadf523e181a549f09ee`, `2026-10-10 11:33:33 UTC`, `UNLICENSE`, not in stock `nixpkgs`)
    - Tiny single-module flake (`nix/module.nix`, 165 lines) exporting `hjemModules.{hjem-impure,default}`. Flake inputs (`nixpkgs`, `hjem`) are test-only; consumers can set `inputs.nixpkgs.follows = ""` and `inputs.hjem.follows = ""`.
    - `planter` script (`hjem-impure`) converts Hjem symlinks to writable copies (`sed -i ""` + `chmod u+w`) and optionally relinks `dotsDir`-prefixed paths to `dotsDirImpure` with assertions guarding missing `dotsDirImpure`, non-string `dotsDir`, and non-existent sources.
    - Tracks active state via `xdg.state.files."HJEM_IMPURE_ACTIVE".text = "0"` (reset on rebuild).
  - **Advantage over stock default**: Clean opt-in escape hatch for rapid dotfile iteration on top of Hjem without rebuilding NixOS for every edit.
  - **Caveat**: Applicable only if adopting `Hjem`; `dotsDir` must be passed as a string `"${./...}"`.

- **[Nix implementation, build/diff tooling, and code quality toolchain] `ndg` (Not a Docs Generator, `feel-co/ndg`)**
  - **Source**: Stock `nixpkgs#ndg` (`2.10.2`, `MPL-2.0`, `broken = false`) & `github:feel-co/ndg` (rev `be53f722bc10093d3e2080cb979700591edaed79`, `2026-12-21 15:06:05 UTC`)
    - Single flake input (`nixpkgs`); exports `packages.x86_64-linux.{default,ndg,ndg-builder,ndg-builder-docs,ndg-docs,nixos-render-docs,nrd}`.
    - Renders `options.json`, RFC 145 doc comments, and standalone Markdown with `nrd` compatibility CLI, local link checks, authoring diagnostics, and optional live preview server (`serve` feature).
  - **Advantage over stock default**: Fast Rust documentation tool used by Hjem/NVF/tack that handles both Nix module options and Markdown sites more flexibly than `nixos-render-docs` or `mdbook`.
  - **Caveat**: Prefer stock `nixpkgs#ndg` (`2.10.2`) for zero extra flake inputs.

- **[Cross-toolkit visual parity] Noctalia GTK3/4 CSS runtime templates + NixOS-safe apply/undo hooks**
  - **Source**: `github:noctalia-dev/noctalia` (`assets/templates/builtin.toml`, `assets/templates/gtk/*`, rev `75567806512148785942533c525e9a6f11d6ee3b`, `2026-12-26 09:14:57 UTC`)
    - `[templates.gtk3]` and `[templates.gtk4]` serialize shared `gtk/apply.sh {{ mode }}` via `hook_async = false` and register `undo-gtk3.sh` / `undo-gtk4.sh`.
    - `gtk3.css` (60 lines) and `gtk4.css` (110 lines) emit `@define-color` semantic tokens plus GTK4 libadwaita `:root` CSS vars (`--warning-*`, `--success-*`, `--shade-color`) and import `noctalia-extensions.css`.
    - `apply.sh` (119 lines) detects read-only symlinks (`[ -w "$resolved" ]`) and replaces them with writable local `gtk.css` files before appending `@import url("noctalia.css");`, then switches `adw-gtk3`/`adw-gtk3-dark` via `gsettings`/`dconf` (skipping gracefully if the theme is absent).
    - `undo-gtk{3,4}.sh` strips the `@import` line via `mktemp` + `awk` and deletes `noctalia.css`, `noctalia-extensions.css`, and `noctalia-extensions/`.
  - **Advantage over stock default**: Live runtime Material Design 3 theming for GTK3/4/libadwaita apps with clean rollback and NixOS store-symlink awareness.
  - **Caveat**: Do not also manage `gtk-{3,4}.0/gtk.css` as a declarative symlink with strict clobbering, or `apply.sh` will fight rebuilds.

- **[Cross-toolkit visual parity] Noctalia Qt5/Qt6 (`qtct`) + KDE `KColorScheme` dual templates**
  - **Source**: `github:noctalia-dev/noctalia` (`assets/templates/builtin.toml`, `assets/templates/qt/qtct.conf`, `assets/templates/kde/kcolorscheme.colors`, rev `75567806512148785942533c525e9a6f11d6ee3b`, `2026-12-26 09:14:57 UTC`)
    - `[templates.qt]` writes a 22-role `QPalette` (`qt/qtct.conf`) to both `$XDG_CONFIG_HOME/qt5ct/colors/noctalia.conf` and `$XDG_CONFIG_HOME/qt6ct/colors/noctalia.conf`.
    - `[templates.kcolorscheme]` writes `kde/kcolorscheme.colors` (146 lines, `rgb_csv` across `[ColorEffects:{Disabled,Inactive}]`, `[Colors:{Button,Complementary,Header,Selection,Tooltip,View,Window}]`, and `[WM]`) to `$XDG_DATA_HOME/color-schemes/noctalia.colors` with `post_action = "kde-color-scheme"`.
  - **Advantage over stock default**: Covers Qt5, Qt6, and KDE apps from the single active Noctalia palette with zero extra tools.
  - **Caveat**: Confirmed `qt/qtct.conf` emits byte-for-byte identical `active_colors`, `disabled_colors`, and `inactive_colors` lines (no dimming for disabled/inactive widgets); prefer `kcolorscheme.colors` paired with `qtengine`/`plasma-integration` for full disabled/inactive effects.

- **[Disk partitioning, filesystem, bootloader, secure boot, initrd] `lanzaboote` + `impermanence` + `sbctl` persistence**
  - **Source**: `github:nix-community/lanzaboote` (rev `0780d2a09dc4b658c0a18194533eea1458a18e9a`, `2026-12-22 20:03:24 UTC`), `github:nix-community/impermanence` (rev `2d2055b71d42671d37737ca52deb45851d4ed51b`, `2026-12-18 17:05:56 UTC`), stock `nixpkgs#sbctl` (`0.18`, `MIT`, `broken = false`)
    - `lanzaboote` exports `nixosModules.{default,lanzaboote}` with `crane`, `flake-compat`, `nixpkgs`, `pre-commit`, and `rust-overlay` inputs.
    - Verified `nix/modules/lanzaboote.nix`: exposes `configurationLimit` (asserted `<= 4` when `measuredBoot.enable`), `pkiBundle`, `autoGenerateKeys.enable`, and `autoEnrollKeys.enable` (with `includeMicrosoftKeys` / `allowBrickingMyMachine` safety assertion).
    - Explicitly impermanence-aware: `generate-sb-keys.service` checks `ConditionPathExists = "!${cfg.pkiBundle}/keys"` specifically noting persisted `pkiBundle` directories under impermanence.
  - **Advantage over stock default**: Stock NixOS has no declarative UEFI Secure Boot UKI signing; `lanzaboote` + `impermanence` + `sbctl` provides end-to-end signed boot with persisted keys.
  - **Caveat**: The candidate's note about disabling `systemd-tpm2-setup` and cleaning stale `nvpcr-anchor.*.cred` is a host-level workaround not shipped by `lanzaboote` itself.

- **[Flake / entry-point architecture & modular directory layout] `mynixos` `mkApp` self-declaring platform-scoped modules (pattern)**
  - **Source**: Pattern extracted from `github:i-am-logger/mynixos` (`lib/mk-app.nix`, rev `cd82f9196c8bca0fd79c70576a3949279c910bc7`, `2026-12-04 17:30:37 UTC`) — adopt as local Nix pattern only (do NOT import `mynixos` as a flake input).
  - **Concrete proof (Lix 2.95.4, `x86_64-linux`)**:
    - Inspected `lib/mk-app.nix` (98 lines): co-locates `options.my.users` (built strictly from `lib` to prevent `_module.args.pkgs` recursion) and `home-manager.users` config (lazy `pkgs = moduleArgs.pkgs or config._module.args.pkgs`).
    - Platform reach is enforced directly by the module system: omitting an app file on a platform causes an immediate `"option does not exist"` error instead of a silent no-op.
    - Single `path` string eliminates option-declaration / option-read path typos; optional `unfree` list is scoped to `my.system.allowedUnfreePackages` only when any user enables the app.
  - **Advantage over stock default**: Eliminates split central-options vs implementation files and prevents silent no-ops or path drift across hosts/platforms with zero extra flake inputs.
  - **Caveat**: Do NOT pull `mynixos` itself as a flake input (it pins a local `git+file:///home/logger/Code/logger/vogix` path and the rejected `vogix` monorepo). Adapt `home-manager.users` to Hjem if Hjem is chosen.

- **[Display protocol, compositor, multi-monitor layout] Catalogued monitor model specs + EDID/HDR assertion layer (pattern)**
  - **Source**: Pattern extracted from `github:i-am-logger/mynixos` (`my/hardware/display/{resolve,monitor-options,layout}.nix`, `monitors/dell/aw3225qf/model.nix`, rev `cd82f9196c8bca0fd79c70576a3949279c910bc7`, `2026-12-04 17:30:37 UTC`) — compositor-neutral local pattern only (do NOT import `mynixos`).
    - Layered precedence: `monitor-options.nix` defaults → `monitors/<vendor>/<model>/model.nix` panel facts (`mkDefault`) → host layout (`position = "auto" | { x; y; } | { leftOf|rightOf|above|below; align; }`, `scale`, `transform`, `mirror`).
    - Pure `resolve.nix` asserts unique monitor names across models, prefix-clash-free `desc:` selectors, `hdr.enable` requiring `bitDepth == 10`, and `hdr.enable` vs `hdr.icc` mutual exclusion.
    - Real-world EDID handling in `aw3225qf/model.nix`: models `trueBlack400` (427/265 nits DP EDID) vs `peak1000` (993/277 nits HDMI EDID) while keeping `mode = "highres"` so HDMI-TMDS links degrade gracefully instead of failing.
    - Pure `layout.nix` reports placement cycles, invalid relations, and mirror/disabled anchors as structured errors without throwing.
  - **Advantage over stock default**: Stock NixOS/compositor configs repeat raw monitor strings and silently allow conflicting HDR/ICC/bit-depth or prefix-colliding `desc:` rules.

- **[Terminal emulator & multiplexer] `herdr` multiplexer (agent-first panes)**
  - **Source**: Stock `nixpkgs#herdr` (`0.9.5`, `Apache-2.0`, `https://herdr.dev`, `https://github.com/herdrdev/herdr/archive/refs/tags/v0.9.5.tar.gz`) + declarative TOML pattern from `github:i-am-logger/mynixos` (`my/users/apps/multiplexers/herdr/default.nix`, rev `cd82f9196c8bca0fd79c70576a3949279c910bc7`, `2026-12-04`)
    - `nix eval --no-write-lock-file --json nixpkgs#herdr` -> `herdr-0.9.5`, `Apache-2.0`, `broken = false`, `mainProgram = "herdr"`, `buildInputs = []` (zero extra flake inputs, minimal binary).
    - Pattern verified in `mynixos`: writes `~/.config/herdr/config.toml` per-file via `pkgs.formats.toml` (leaving `~/.config/herdr` writable for `session.json`/`plugins.json`), sets `update.version_check = false` and `update.manifest_check = false`, and asserts plugin keys neither collide nor shadow `herdr 0.9.5` built-in `prefix+*` / `ctrl+v` bindings.
  - **Advantage over stock default**: Dedicated agent-multiplexing workflow with zero extra flake inputs and clean `Apache-2.0` licensing.
  - **Caveat**: No bundled NixOS/HM module; upstream plugin installers mutate `config.toml` imperatively (incompatible with read-only store symlinks), so plugins require manual packaging + activation registration.

- **[Core CLI replacements] Jujutsu (`jj`) + `difft` structural diffing**
  - **Source**: Stock `nixpkgs#jujutsu` (`0.48.0`, `Apache-2.0`, `https://jj-vcs.dev/`) + `nixpkgs#difftastic` (`0.72.0`, `MIT`, `https://github.com/Wilfred/difftastic`) + config pattern from `github:i-am-logger/mynixos` (`my/users/apps/jujutsu/default.nix`, rev `cd82f9196c8bca0fd79c70576a3949279c910bc7`, `2026-12-04`)
    - `nix eval --no-write-lock-file --json nixpkgs#jujutsu` -> `jujutsu-0.48.0`, `Apache-2.0`, `broken = false`, `mainProgram = "jj"`.
    - `nix eval --no-write-lock-file --json nixpkgs#difftastic` -> `difftastic-0.72.0`, `MIT`, `broken = false`, `mainProgram = "difft"`.
    - Pattern verified in `mynixos`: renders `xdg.configFile."jj/config.toml"` via `pkgs.formats.toml` using `programs.jujutsu.settings` as a merge point (for user identity/signing) with `ui.diff.tool = [ "difft" "--color=always" "$left" "$right" ]`.
  - **Advantage over stock default**: Modern Git-compatible VCS paired with syntax-aware structural diffs, purely from stock `nixpkgs` with zero extra flake inputs.
  - **Caveat**: Adopt as config pattern only (do NOT import `mynixos`). `mynixos` leaves `programs.jujutsu.enable` off only because it keeps `jj` in `devenv` rather than the host closure.

- **[Core CLI replacements] `lsd` (declarative `blocks`/grouping/symlink-arrow)**
  - **Source**: Stock `nixpkgs#lsd` (`1.2.0`, `Apache-2.0`, `https://github.com/lsd-rs/lsd`) + declarative config pattern from `github:i-am-logger/mynixos` (`my/users/apps/file-utils/lsd/default.nix`, rev `cd82f9196c8bca0fd79c70576a3949279c910bc7`, `2026-12-04`)
    - `nix eval --no-write-lock-file --json nixpkgs#lsd` -> `lsd-1.2.0`, `Apache-2.0`, `broken = false`, `mainProgram = "lsd"`.
    - Pattern verified in `mynixos`: configures `programs.lsd.settings` with `blocks`, `sorting.dir-grouping = "first"`, `recursion.depth = 2`, `icons.when = "auto"`, and `symlink-arrow = "~>"`.
  - **Advantage over stock default**: Fast Rust `ls` replacement with icons, grouping, and structured columns purely from stock `nixpkgs` (zero extra flake inputs).
  - **Caveat**: Overlaps with `eza` (still in `CANDIDATES.md`) — pick one modern `ls` replacement during architecture selection.

- **[System security, sandboxing, service hardening] Pinned-flakeDir `nopasswdRebuild` sudoers + locked `auditd` (pattern)**
  - **Source**: Pattern extracted from `github:i-am-logger/mynixos` (`my/security/default.nix`, rev `cd82f9196c8bca0fd79c70576a3949279c910bc7`, `2026-12-04`) verified against stock `nixpkgs` (`nixos/modules/security/{audit,auditd,sudo}.nix`)
    - Confirmed exact `nixpkgs` options in `audit.nix`: `security.audit.enable` (supports `"lock"` -> `-e 2`), `backlogLimit` (also emits `audit_backlog_limit=` kernel param), `failureMode` (`"printk"`), and `systemd.services.audit-rules-nixos`.
    - Sudoers pattern pins `NOPASSWD` to exact `/run/current-system/sw/bin/nixos-rebuild {switch,boot,test} --flake ${flakeDir}` with regex assertion `[A-Za-z0-9/._-]+` (blocks `#` comments and bare wildcard args).
    - Non-stalling locked `auditd`: `enable = "lock"`, `failureMode = "printk"`, `--backlog_wait_time`, `restartIfChanged = !cfg.auditRules.lock`, `stopIfChanged = false`, `after = [ "local-fs.target" "systemd-tmpfiles-setup.service" ]`, and skips `-w /etc/nixos/` when symlinked to a user git checkout.
  - **Advantage over stock default**: Prevents stalling under audit backlog pressure, prevents broken rule reloads when immutable (`-e 2`), and narrows passwordless rebuild scope compared to bare `nixos-rebuild` sudoers rules — zero extra flake inputs.
  - **Caveat**: Pattern only (do NOT import `mynixos`). Verify `extraRules` compatibility if choosing `security.sudo-rs` over C `sudo`; `nopasswdRebuild` remains a convenience trade-off when the user can edit `${flakeDir}`.

- **[Networking, Wi-Fi, DNS, firewall, Bluetooth] Self-hosted `headscale` with Tor-ready `magic_dns` & local-only DERP**
  - **Source**: Stock `nixpkgs#headscale` (`0.29.9`, `BSD-3-Clause`, `https://github.com/juanfont/headscale`) + `nixos/modules/services/networking/headscale.nix` + pattern from `github:i-am-logger/mynixos` (`my/network/headscale/default.nix`, rev `cd82f9196c8bca0fd79c70576a3949279c910bc7`, `2026-12-04`)
    - `nix eval --no-write-lock-file --json nixpkgs#headscale` -> `headscale-0.29.9`, `BSD-3-Clause`, `broken = false`, `mainProgram = "headscale"`.
    - Confirmed `nixpkgs` options: `services.headscale.{address,port,settings.dns.magic_dns,settings.dns.base_domain,settings.policy.path,settings.derp.{urls,paths,auto_update_enabled},settings.prefixes}` (with assertion requiring non-empty `base_domain` when `magic_dns` is enabled).
    - Pattern verified in `mynixos`: binds `address = "[::]"` to avoid boot races before `tailscale0` exists while scoping firewall strictly to `networking.firewall.interfaces.tailscale0.allowedTCPPorts`, disables public DERP relays (`urls = [ ]`, `auto_update_enabled = false`) with a localhost-only dummy DERP map for direct WireGuard mesh, generates JSON ACL policy, and optionally injects a Tor `.onion` `HEADSCALE_SERVER_URL` via `EnvironmentFile`.
  - **Advantage over stock default**: Fully self-hosted, zero-public-relay Tailscale-compatible control server with declarative ACLs and MagicDNS purely from stock `nixpkgs`.
  - **Caveat**: Optional server/mesh component; do NOT import `mynixos`.

- **[Cross-toolkit visual parity] `noctalia-dev/community-templates` catalog & `gtk_extension` architecture**
  - **Source**: `github:noctalia-dev/community-templates` (rev `e970db1e591d8ca730630600f3f413ee31a71613`, `2026-12-24T04:41:08Z`, actively maintained)
  - **Concrete proof**:
    - `nix flake prefetch --json github:noctalia-dev/community-templates` -> `/nix/store/9xdzjsv9gcxr90x5333jxrgkqj998j9k-source`.
    - Contains **130** `template.toml` manifests (exceeds claimed 120+) supporting `requires_path`, `output_path_dynamic`, `input_path_modes`, `input_path_dynamic`, `undo_hook`, `post_action`, and `gtk_extension = "gtk3"|"gtk4"`.
    - Verified native `gtk_extension` support in `nixpkgs#noctalia` (`5.8.0`): `src/theme/gtk_extensions.{h,cpp}` and `src/theme/template_apply_service.cpp`, actively used by `thunar/template.toml` (`gtk_extension = "gtk3"`).
  - **Advantage over stock default**: Declarative per-app live theming catalog tightly integrated with Noctalia `5.8.0`; `gtk_extension` isolates app-specific CSS into `noctalia-extensions/` without polluting shared `gtk.css`.
  - **Caveat**: No `flake.nix` or NixOS module (consumed at runtime via Noctalia or pinned as a non-flake source). Template hooks execute as the user on every theme switch; audit enabled templates.

- **[Cursor theme & icon theme] Luminance-aware `papirus-icons` HSV folder-recoloring + `gsettings` variant hook**
  - **Source**: `github:noctalia-dev/community-templates` (`papirus-icons/{template.toml,apply.sh,colors,papirus-folders}`, rev `e970db1e591d8ca730630600f3f413ee31a71613`, `2026-12-24`) + stock `nixpkgs#papirus-icon-theme` (`20260801`) + `nixpkgs#papirus-folders` (`1.14.0`, `MIT`, `broken = false`)
    - Verified `papirus-icons/apply.sh`: computes `LUMA=$(( (SR*299 + SG*587 + SB*114) / 1000 ))` to switch `Papirus-Dark`/`Papirus-Light` via `gsettings`, performs weighted HSV matching (`WH=10, WS=1, WV=0.3`, saturation-weighted hue distance) in `awk`, and explicitly handles NixOS read-only store themes (resolves `XDG_DATA_DIRS` via `readlink -f`, copies to `$HOME/.local/share/icons/$variant`, runs `chmod -R u+w`).
  - **Advantage over stock default**: Automatically switches light/dark icon polarity and closest folder hue on runtime palette changes with zero extra flake inputs.
  - **Caveat**: Creates mutable copies of `Papirus`/`Papirus-Dark`/`Papirus-Light` in `~/.local/share/icons/` (disk usage and stale icons after package upgrades unless refreshed). Requires `gawk`-compatible `strtonum` in `PATH`.

- **[Cross-toolkit visual parity] Native Noctalia `firefox-theme` Pywalfox host**
  - **Source**: `github:noctalia-dev/community-templates` (`pywalfox/{template.toml,pywalfox.json,README.md}`, rev `e970db1e591d8ca730630600f3f413ee31a71613`, `2026-12-24`) + stock `nixpkgs#noctalia` (`5.8.0`)
    - `pywalfox/template.toml` uses zero shell hooks — only `post_action = "firefox-theme"`.
    - Confirmed natively built into `nixpkgs#noctalia` (`5.8.0`): `src/theme/firefox_theme/firefox_theme.{h,cpp}`, `src/cli/schema_firefox_theme.h`, `src/main.cpp:300` (`noctalia firefox-theme <install|uninstall|update|dark|light|auto|host|...>`), and `src/theme/template_engine.cpp:1856`.
  - **Advantage over stock default**: Eliminates the separate `python-pywalfox` / `nixpkgs#pywalfox-native` (`2.9.0`) daemon; Noctalia itself installs `~/.mozilla/native-messaging-hosts/pywalfox.json` and pushes live theme updates to running Firefox profiles.
  - **Caveat**: Overwrites shared `$XDG_CACHE_HOME/wal/colors.json` with a partial palette (some slots intentionally empty), and still requires the Firefox Pywalfox add-on.

- **[Cross-toolkit visual parity] Unified `chromium-based` `BrowserThemeColor` policy template**
  - **Source**: `github:noctalia-dev/community-templates` (`chromium-based/{template.toml,color.json,apply.sh,privileged.sh,README.md}`, rev `e970db1e591d8ca730630600f3f413ee31a71613`, `2026-12-24`)
    - `color.json` emits `{ "BrowserThemeColor": "{{ colors.surface.default.hex }}" }` across Chrome, Chromium, ungoogled-chromium, Brave (incl. Origin), Chrome for Testing, and Helium via `output_path_dynamic`, `post_hook` (`timeout 5s` `--refresh-platform-policy --no-startup-window`), and `undo_hook`.
    - `README.md` documents a zero-elevation declarative NixOS setup using `systemd.tmpfiles.settings."10-noctalia-chromium"."/etc/chromium/policies/managed/noctalia-color.json".f = { user = ...; group = "users"; mode = "0644"; argument = "{}"; };` (`f`, not `f+`, preserves live colors across rebuilds without `pkexec`/`sudo`).
  - **Advantage over stock default**: Single template covers all major Chromium derivatives with live policy refresh and declarative NixOS tmpfiles provisioning.
  - **Caveat**: Machine-wide policy affecting all profiles/users (personal machines only; shows *"Managed by your organization"*). Live `--refresh-platform-policy` requires Chromium >=142.

- **[Cross-toolkit visual parity] Zen Browser `prefers-color-scheme` dual-mode `userChrome.css`/`userContent.css`**
  - **Source**: `github:noctalia-dev/community-templates` (`zen-browser/{template.toml,zen-userChrome.css,zen-userContent.css,apply.sh,README.md}`, rev `e970db1e591d8ca730630600f3f413ee31a71613`, `2026-12-24`) + verified `github:0xc000022070/zen-browser-flake`
    - `template.toml` defines two serialized entries (`hook_async = false`) outputting to `$XDG_CACHE_HOME/noctalia/zen-browser/zen-userChrome.css` and `zen-userContent.css`.
    - `zen-userChrome.css` defines dual `@media (prefers-color-scheme: dark)` / `@media (prefers-color-scheme: light)` palettes mapped from Noctalia color roles.
    - `apply.sh` discovers profiles with `prefs.js` (`mindepth 2 -maxdepth 2`) under `$XDG_CONFIG_HOME/zen` and `$HOME/.zen`, prepends `@import` idempotently via `write_if_changed` (`cmp -s`), and sets `devtools.chrome.enabled` + `toolkit.legacyUserProfileCustomizations.stylesheets` in `user.js`.
  - **Advantage over stock default**: Covers Zen's browser chrome and internal pages with dual light/dark parity using serialized, non-clobbering hooks.
  - **Caveat**: Writes through existing symlinks (avoid read-only HM store symlinks for `userChrome.css`/`userContent.css`/`user.js`), requires Zen restart (no live reload), requires `Website Appearance = Auto` + matching GTK color scheme, and `about:logins`/`about:protections` sections are documented as broken.

- **[Core CLI replacements] `eza` native `theme.yml` palette theming**
  - **Source**: Stock `nixpkgs#eza` (`0.23.5`, `EUPL-1.2`, `broken = false`, `src` tag `v0.23.5`, `https://github.com/eza-community/eza`, HEAD `471bfbc7...`) + `github:noctalia-dev/community-templates` (`eza/{template.toml,theme.yml,README.md}`)
    - `template.toml` is purely declarative (zero `post_hook` scripts), writing directly to `$XDG_CONFIG_HOME/eza/theme.yml`.
    - `theme.yml` covers file kinds, permissions, sizes, ownership, git status, file types, metadata, and symlinks using Noctalia semantic/terminal tokens.
  - **Advantage over stock default**: Clean, zero-hook native YAML theming in `eza` `0.23.5` (exceeds v0.20.0 requirement), replacing plain `ls` and brittle `LS_COLORS` strings.
  - **Caveat**: `LS_COLORS` and `EZA_COLORS` take precedence over `theme.yml` and must be unset in shell init.

- **[Essential GUI apps] `sioyek` PDF viewer (themeable via `noctalia.config`)**
  - **Source**: Stock `nixpkgs#sioyek` (`2.0.0-unstable-2026-11-04`, `GPL-3.0-only`, `broken = false`, `https://sioyek.info/`, `ahrm/sioyek` HEAD `2f4645da...`) + `github:noctalia-dev/community-templates` (`sioyek/{template.toml,sioyek.config,apply.sh,README.md}`)
    - `template.toml` gates generation with `requires_path = "$XDG_CONFIG_HOME/sioyek"` and writes `$XDG_CONFIG_HOME/sioyek/themes/noctalia.config`.
    - `apply.sh` converts `#RRGGBB` hex colors to Sioyek's 0–1 RGB floats via `awk` and appends `source ...` to `prefs_user.config`.
  - **Advantage over stock default**: Fast keyboard-centric technical PDF viewer with synced highlight/UI/status-bar colors purely from stock `nixpkgs`.
  - **Caveats**: `buildInputs` pulls Qt6 + `qt3d` + `qtspeech` + `mupdf` (`["gumbo","harfbuzz","jbig2dec","mujs","mupdf","openjpeg","qt3d","qtbase","qtspeech","qtwayland"]`). `apply.sh` hard-exits (`exit 1`) if `$XDG_CONFIG_HOME/sioyek/prefs_user.config` does not exist yet and mutates it in place (avoid read-only HM store symlinks for `prefs_user.config`); no live reload command.

- **[Terminal emulator & multiplexer] `tuios` (`Gaurav-Gosain/tuios`) terminal UI OS / multiplexer**
  - **Source**: Stock `nixpkgs#tuios` (`0.13.3`, `MIT`, `broken = false`, `buildInputs = []`, `src` tag `v0.13.3`, `https://github.com/Gaurav-Gosain/tuios`, HEAD `a58ce35d...`) + `github:noctalia-dev/community-templates` (`tuios/{template.toml,tuios.json,README.md}`)
    - **Repo correction**: Candidate and `community-templates/tuios/README.md` cite `Crmne/tuios`, which is unreachable/private (`git ls-remote` fails with auth prompt); the real upstream repo packaged in `nixpkgs` is `Gaurav-Gosain/tuios`.
    - `template.toml` is purely declarative (zero `post_hook` scripts), gated by `requires_path = "$XDG_CONFIG_HOME/tuios"`, writing `$XDG_CONFIG_HOME/tuios/themes/noctalia.json` with ANSI + `chrome.{accent,accent_bright,success,warning,error,info,surface}` roles.
  - **Advantage over stock default**: Zero-dependency static TUI workspace/multiplexer (`buildInputs = []`) with clean native JSON theming purely from stock `nixpkgs`.

- **[Terminal emulator & multiplexer] `rio` GPU terminal (`theme.toml` + hot-switch)**
  - **Source**: Stock `nixpkgs#rio` (`0.5.32`, `MIT`, `broken = false`, `src` tag `v0.5.32`, `https://github.com/raphamorim/rio`, HEAD `c04310a6...`) + `github:noctalia-dev/community-templates` (`rio/{template.toml,rio.toml,apply.sh,README.md}`)
    - `buildInputs`: `["oniguruma","gcc","fontconfig","libglvnd","libxkbcommon","vulkan-loader","libx11","libxcursor","libxi","libxrandr","libxcb","wayland"]` (leaner than Ghostty's GTK4/`libadwaita`/GStreamer closure; zero Qt/GTK).
    - `template.toml` writes `$XDG_CONFIG_HOME/rio/themes/noctalia.toml`.
  - **Advantage over stock default**: Lightweight hardware-accelerated Wayland/Vulkan terminal with native TOML theme files purely from stock `nixpkgs`.
  - **Caveats**: `apply.sh` mutates `$XDG_CONFIG_HOME/rio/config.toml` in place via `sed -i` (conflicts with read-only Nix/HM symlinks; set `theme = "noctalia"` declaratively instead) and issues no reload command. Overlaps with already-verified `Ghostty` (`1.4.0`).

- **[Cross-toolkit visual parity] `dynamic-theme.lua` OKLCH wallpaper→Base16 Neovim bridge (pattern)**
  - **Source**: `github:LeeKrane/nixos-dotfiles` (`modules/nixvim/lua/dynamic-theme.lua`, 400 lines, HEAD `132025954e6ab75d2f569826a017217595445eeb`)
    - Uses `mini.colors` (`adjust_lightness = false`, `gamut_clip = "chroma"`) to convert colors in OKLCH/OKLab space, rotates the Base16 hue wheel uniformly (capped at ±15°, gated by chroma `>= 0.03`), and computes WCAG relative luminance contrast + OKLab distance.
    - Watches parent directory inode (`vim.uv.new_fs_event()` + `vim.uv.fs_stat(dir).ino`) with 300ms debounce, `vim.schedule_wrap` (avoids `E5560` fast-context errors), `poll_for_dir` recovery if deleted/recreated, and skips watching in headless runs (`UIEnter` autocmd).
  - **Advantage over stock default**: Live, contrast-guarded, inode-resilient wallpaper→Base16 Neovim theming without restarting Neovim or polling in a background daemon.
  - **Caveat**: Adopt as a **pattern** / vendored Lua module — hardcodes end-4's `$XDG_STATE_HOME/quickshell/user/generated/material_colors.scss` format (adapt parser if paired with Noctalia/Matugen) and requires `mini.colors`.

- **[Cross-toolkit visual parity] `QT_QPA_PLATFORMTHEME=kde` + `darkly` Qt style (`plasma-integration`)**
  - **Source**: Stock `nixpkgs#kdePackages.plasma-integration` (`6.8.4`, `broken = false`) + `nixpkgs#darkly` (`0.5.49`, `GPL-2.0-or-later`, `broken = false`, `https://github.com/Bali10050/Darkly`, HEAD `a5328c392146...`, `src` tag `v0.5.49`); pattern from `LeeKrane/nixos-dotfiles` (`modules/home/desktop/apps.nix`, rev `132025954e6ab75d2f569826a017217595445eeb`)
    - `plasma-integration` `buildInputs`: `["qtbase","qtwayland","libxcursor"]`.
    - `darkly` `buildInputs`: `["qtbase","kconfig","kcoreaddons","kcmutils","kguiaddons","ki18n","kiconthemes","kwindowsystem","kcolorscheme","kdecoration","kirigami-wrapped"]`.
    - Companion `nixpkgs#kdePackages.breeze` (`6.8.4`, `broken = false`) available.
  - **Advantage over stock default**: Enables live Qt6/Dolphin color syncing from `~/.config/kdeglobals` with a modern Breeze-derived style purely from stock `nixpkgs` (zero extra flake inputs), instead of static `qtct` palettes.
  - **Caveats**: Qt6-only — `nixpkgs#darkly-qt5` / `darkly-qt` has been removed (`error: 'darkly-qt' has been removed due to outdated KF5 dependencies`). Pulls KDE Frameworks 6 (`kirigami-wrapped`, `kcmutils`, `kdecoration`, etc.). Requires a palette generator writing `~/.config/kdeglobals`. Compare with `qtengine` (`kossLAN/qtengine`) still in `CANDIDATES.md`.

- **[Display protocol, compositor, multi-monitor layout] Bidirectional Nix + GUI settings layering (`krane-ii-settings` pattern)**
  - **Source**: `github:LeeKrane/nixos-dotfiles` (`modules/home/desktop/ii-settings.nix`, HEAD `132025954e6ab75d2f569826a017217595445eeb`)
    - Splits Nix-owned keys (`krane.hypr.settings` + `guiLocked`) and monitor/idle baselines from sparse GUI overrides (`hosts/<host>/ii-settings.json`) via a generated `KRANE_II_SETTINGS_MANIFEST` JSON.
    - Enforces build-time `assertions` against unknown keys, Nix/GUI key overlap, `idle` coherence, and `guiLocked` schema membership.
    - Launches `krane-ii-settings boot-check` via `execOnce` for a 15s display revert timer unless confirmed.
  - **Advantage over stock default**: Lets declarative Nix and runtime GUI adjustments coexist with zero silent override bugs and safe display rollback.
  - **Caveat**: Adopt as an architectural **pattern** only — the concrete implementation is tightly coupled to Hyprland + `illogical-impulse` (`quickshell/ii`, `settings.qml`, `hypridleconfigurator.py`, `custom/krane_gui.lua`) and a local `pkgs/krane-ii-settings` script.

- **[Flake / entry-point architecture & modular directory layout] Dual-channel host metadata + `flake.nix` assertion checks (pattern)**
  - **Source**: `github:LeeKrane/nixos-dotfiles` (`flake.nix`, HEAD `132025954e6ab75d2f569826a017217595445eeb`)
    - Auto-discovers `hosts/*` directories with validated `host.nix` metadata (`system`, `role` in `["desktop","server"]`, `board` in `[null,"rpi4","rpi5"]`, `image` in `[null,"sd"]`), rejecting unknown attributes and mismatched role/board/system combos via `assertMsg`.
    - Swaps `nixpkgs-stable` / `home-manager-stable` (`release-26.05`) / `nixvim-stable` (`nixos-26.05`) for server hosts while desktops track `nixpkgs-unstable`.
    - Verified `checks.${system}`: `no-flake-nixconfig` (prevents direnv prompts), `lua-syntax` (`pkgs.lua5_4/bin/luac -p` on rendered Lua, throws if empty), `user-option` (`extendModules` rename propagation across `users.users`, `home-manager`, `git`, `trusted-users`, `greetd`, `ssh`, `xkb`), `server-eval` (evaluates fixture hosts on NixOS `26.05`).
  - **Advantage over stock default**: Catches host metadata typos, accidental top-level `nixConfig`, syntax errors in generated configs, and broken user/host parameterization at eval/check time with zero extra tooling.
  - **Caveat**: Adopt as a **pattern** only (skip `nixos-raspberrypi` / `ii-overlay` / Hyprland checks unless actually targeting Pis or `illogical-impulse`).

- **[Core CLI replacements] `delta` (`enableGitIntegration` + `navigate`) & `pay-respects`**
  - **Source**: Stock `nixpkgs#delta` (`0.25.0`, `MIT`, `broken = false`, `mainProgram = "delta"`, `buildInputs: ["oniguruma","libgit2","sqlite"]`, `https://github.com/dandavison/delta`, HEAD `61dfa322d291...`) + `nixpkgs#pay-respects` (`0.9.0`, `AGPL-3.0-or-later`, `broken = false`, `mainProgram = "pay-respects"`, `buildInputs = []`, `https://codeberg.org/iff/pay-respects`, HEAD `b9ffb66685e4...`); companions `nixpkgs#ripgrep` (`16.0.0`), `nixpkgs#fzf` (`0.76.0`), `nixpkgs#bat` (`0.27.0`), `nixpkgs#nix-index` (`0.1.12`, `broken = false`); optional flake `github:nix-community/nix-index-database` (HEAD `4894db370ace...`).
    - Pattern verified in `LeeKrane/nixos-dotfiles` (`modules/home/common/git.nix`): `programs.delta = { enable = true; enableGitIntegration = true; options.navigate = true; }`.
  - **Advantage over stock default**: Syntax-highlighted navigable Git diffs (`delta`) and zero-dependency Rust command correction (`pay-respects`, replacing slow Python `thefuck`), plus `ripgrep`/`fzf`/`bat` live-grep workflow — all purely from stock `nixpkgs`.
  - **Caveat**: `pay-respects` is `AGPL-3.0-or-later` (distinct from MIT tools).

- **[Primary editor / IDE environment] Standalone `nixvim` (`packages.nvim` / `nvim-stable`)**
  - **Source**: `github:nix-community/nixvim` (HEAD `073d2ee99c5de9550b2b9ee597abf9dd7eadefca`), pattern from `github:LeeKrane/nixos-dotfiles` (`flake.nix`, `modules/nixvim/default.nix`, HEAD `132025954e6ab75d2f569826a017217595445eeb`)
    - Verified `nixvim` `flake.nix`: minimal clean inputs (`nixpkgs`, `systems` `flake = false`, `flake-parts` with `nixpkgs-lib.follows = "nixpkgs"`), `allow-import-from-derivation = false`.
    - Verified standalone invocation: `inputs.nixvim.lib.evalNixvim { modules = [ ./modules/nixvim { nixpkgs.pkgs = pkgs; } ]; }` -> `.config.build.package`, reusing the flake's `pkgs`/overlays without duplicate evaluation, paired with `performance.byteCompileLua` (`configs`, `plugins`, `nvimRuntime`).
  - **Advantage over stock default**: Produces a self-contained, reproducible Neovim package runnable via `nix run .#nvim` independent of Home Manager/NixOS rebuilds, with Lua bytecode compilation.
  - **Caveats**: Upstream `nixvim` `flake.nix` embeds `nixConfig.extra-substituters` (`nix-community.cachix.org`, prompts unless trusted/rejected). Decoupling with `version.enableNixpkgsReleaseCheck = false` trades version-skew safety for avoiding a second `nixpkgs` evaluation.

- **[Kernel, CPU/I/O schedulers, memory/swap, power management] High-swappiness `zramSwap` (100% RAM, `zstd`)**
  - **Source**: Stock `nixpkgs` (`nixos/modules/config/zram.nix`), pattern from `github:LeeKrane/nixos-dotfiles` (`modules/nixos/desktop/boot.nix`, HEAD `132025954e6ab75d2f569826a017217595445eeb`)
    - Verified pure stock NixOS options (`zramSwap.enable = true`, `memoryPercent = 100`, `algorithm = "zstd"`) + `boot.kernel.sysctl` (`vm.swappiness = 180`, `vm.page-cluster = 0`, `vm.watermark_boost_factor = 0`, `vm.watermark_scale_factor = 125`). Zero extra flake inputs.
  - **Advantage over stock default**: Standard Arch-wiki zram-only tuning; prioritizes fast compressed RAM over evicting file cache and disables seek readahead (`page-cluster = 0`).
  - **Caveat**: Variant of already-verified `zramSwap (zstd, 50%) + swapfile fallback`. Pick one during build: 100% zram-only skips disk swap (no hibernate), while 50%+swapfile gives extra OOM headroom and hibernate support.

- **[Essential GUI apps] `qview` (`7.1`) & `mission-center` (`1.2.0`)**
  - **Source**: Stock `nixpkgs#qview` (`7.1`, `GPL-3.0-or-later`, `broken = false`, `https://interversehq.com/qview/`) + `nixpkgs#mission-center` (`1.2.0`, `GPL-3.0-only`, `broken = false`, `https://gitlab.com/mission-center-devs/mission-center`) — zero extra flake inputs.
    - `qview` `7.1` matches latest upstream `jurplel/qView` tag `7.1` (HEAD `b8b993a5e0433ba7fa066e68d2346cc7dd1a7a8c`); `buildInputs`: `["qtbase","qttools","qtimageformats","qtsvg","kimageformats"]` (covers PNG/JPEG/AVIF/JXL/HEIC/SVG natively).
    - `mission-center` `1.2.0` matches latest upstream `mission-center-devs/mission-center` tag `v1.2.0` (HEAD `480f2c0c82439e9d026717f2b0368e492e4e0674`); `buildInputs`: `["appstream-glib","blueprint-compiler","cairo","dbus","desktop-file-utils","gdk-pixbuf","gettext","glib","graphene","gtk4","libadwaita","libdrm","mesa-libgbm","pango","sqlite","systemd-minimal-libs","wayland"]`.
  - **Advantage over stock default**: Ultra-lean native Qt6 image viewer (`qview`) and modern GTK4/libadwaita GUI resource monitor with GPU/VRAM/CPU/disk/network graphs (`mission-center`), both tracking latest upstream tags cleanly in stock `nixpkgs`.

- **[Session/display manager, screen locker, idle daemon] `noctalia-greeter` (`noctalia-dev/noctalia-greeter`)**
  - **Source**: Stock `nixpkgs#noctalia-greeter` (`1.7.3`, `MIT`, `https://github.com/noctalia-dev/noctalia-greeter`)
  - **Upstream recency**: Latest tag `v1.7.3` (`559bb9691e0ead9fecc19a7e6bc3dcb176ee10bf`) matches stock `nixpkgs`; upstream `HEAD` `6121839c7b177bc5366c0bb346c23a3cd26eaa29` (via `git ls-remote`).
    - `nixpkgs#noctalia-greeter` -> `noctalia-greeter-1.7.3`, `MIT`, `broken = false`.
    - `buildInputs` (zero Qt, zero GTK): `bash`, `cairo`, `fontconfig`, `freetype`, `glib`, `libglvnd`, `libjxl`, `librsvg`, `libwebp`, `libxkbcommon`, `libxml2`, `nlohmann_json`, `pango`, `stb`, `tomlplusplus`, `wayland`, `wayland-protocols`, `wlroots`.
    - Stock `nixpkgs` module `nixos/modules/services/display-managers/noctalia-greeter.nix` (`services.displayManager.noctalia-greeter`) wires `greetd`, `accounts-daemon`, `systemd.tmpfiles.settings."10-noctalia-greeter"`, `cursorTheme`, and `passwordlessSyncUsers`.
  - **Advantage over stock default**: Purpose-built graphical `greetd` login greeter on a bundled wlroots compositor with zero Qt/GTK closure bloat and native Noctalia wallpaper/palette/layout parity (lighter than GDM/SDDM and tighter ecosystem fit than GTK-based `regreet`).
  - **Caveat**: Stock module symlinks `/var/lib/noctalia-greeter/greeter.toml` read-only, which warns that mutable state (e.g. most recently used session) is clobbered on activation/boot until moved upstream.

- **[Wallpaper / lockscreen / greeter visual consistency] Constrained `--sync` Polkit greeter appearance sync**
  - **Source**: `noctalia-dev/noctalia-greeter` (`src/tools/secure_appearance_sync.cpp`) + stock `nixpkgs/nixos/modules/services/display-managers/noctalia-greeter.nix:142-158`
  - **Verification**:
    - Inspected `secure_appearance_sync.cpp`: enforces `PKEXEC_UID` presence and `PKEXEC_UID == SUDO_UID` check, `O_RDONLY | O_DIRECTORY | O_CLOEXEC | O_NOFOLLOW` dirfd opens, non-blocking exclusive `flock` (`LOCK_EX | LOCK_NB`), strict staging directory path validation, `O_CREAT | O_EXCL | O_NOFOLLOW` snapshot copies, and `sync.toml` schema + `appearance.palette` validation before commit.
    - Stock NixOS module emits a narrowly scoped `security.polkit.extraConfig` rule matching `action.id == "org.noctalia.greeter.sync-appearance"`, exact `program == "${getExe' cfg.package "noctalia-greeter-apply-appearance"}"`, `user == "root"`, `subject.local && subject.active`, and `cfg.passwordlessSyncUsers` (with assertion validating every user exists).
  - **Advantage over stock default**: Allows active desktop sessions to sync wallpaper, palette, theme mode, font, and monitor layout into `/var/lib/noctalia-greeter/sync.toml` without granting broad passwordless root or mutating declarative `greeter.toml`.

- **[Essential GUI apps] `Luciole` native Wayland file manager (`noctalia-dev/luciole`)**
  - **Source**: Stock `nixpkgs#luciole` (`1.3.0`, `MIT`) & `github:noctalia-dev/luciole`
  - **Upstream recency**: rev `c719bd8dcf5864f22b6d41f3c4327ea5089d34e3` (`2026-12-26 19:19:37`, `VERSION` = `1.3.0`, exact match with stock `nixpkgs`).
    - `nixpkgs#luciole` -> `luciole-1.3.0`, `MIT`, `broken = false`.
    - `buildInputs` (zero Qt, zero GTK): `wayland`, `wayland-protocols`, `libglvnd`, `libxkbcommon`, `freetype`, `fontconfig`, `cairo`, `glib`, `curl`, `libxml2`, `pango`, `harfbuzz`, `libpng-apng`, `libarchive`, `xz`, `acl`, `libwebp`, `gdk-pixbuf`, `librsvg`, `stb`, `nlohmann_json`, `tomlplusplus`, `glib-networking`, `gsettings-desktop-schemas`, `shared-mime-info`.
    - Flake has single input (`nixpkgs`) and exports `overlays.default`, `packages.default`, `apps.default`, `devShells.default`, `checks.{package,module-config,headless-cli}`, `homeModules.default`, `hjemModules.default`, and `nixosModules.default`.
  - **Advantage over stock default**: Native zero-Qt/GTK Wayland file manager using Noctalia's rendering/controls with declarative HM/Hjem/NixOS module support.
  - **Caveat**: No NixOS/HM module in stock `nixpkgs` yet; use upstream flake module with `inputs.nixpkgs.follows = "nixpkgs"` for declarative config/portal wiring.

- **[Display protocol, compositor, multi-monitor layout] `Umbriel` Wayland compositor display/color stack (`noctalia-dev/umbriel`)**
  - **Source**: Stock `nixpkgs#umbriel` (`1.1.0`, `MIT`) & `github:noctalia-dev/umbriel`
  - **Upstream recency**: rev `2c892bb8aaa3963b1446d2fe74d066c5259e9223` (`2026-12-26 23:46:19`, `VERSION` = `1.1.0`, exact match with stock `nixpkgs`); 2-input flake (`nixpkgs` + `xdg-desktop-portal-umbriel` following `nixpkgs`).
    - `nixpkgs#umbriel` -> `umbriel-1.1.0`, `MIT`, `broken = false`.
    - `buildInputs` (zero Qt, zero GTK): `wayland`, `wayland-protocols`, `wlroots`, `libxkbcommon`, `libinput`, `libei`, `systemd`, `libdisplay-info`, `pixman`, `tomlplusplus`, `libglvnd`, `nlohmann_json`, `libdrm`, `mesa-libgbm`, `libxcb`, `libxcb-wm`, `lcms2`, `jemalloc`, `cairo`, `pango`.
    - Stock `nixpkgs` includes `nixos/modules/programs/wayland/umbriel.nix` (`programs.umbriel`, wiring `restartIfChanged = false`, `enableDefaultPath = false`, `/share/umbriel/effects`, and `xdg-desktop-portal-umbriel`).
    - Confirmed in upstream `src/`: `wp_color_manager_v1` (ICC v2/v4, parametric, mastering display primaries, `set_primaries`, `set_tf_power`), `sdr_white` (`80.0..1000.0`), `sdr_transfer`, `sdr_gamut` (`"srgb"` 3D ICC LUT requiring FP16 output renderer), `vrr = "fullscreen_any"`, and `output-create` virtual outputs via headless child backend.
    - Flake exports `overlays.default`, `packages.{default,xdg-desktop-portal-umbriel}`, `homeModules.default`, `hjemModules.default`, `nixosModules.default`.
  - **Advantage over stock default**: Full Wayland color-management, HDR/SDR gamut mapping, VRR, and virtual-output compositor with zero Qt/GTK deps and native Noctalia ecosystem alignment.

- **[Cross-toolkit visual parity] Noctalia `app_icon_source` & unified `app_icon_color` tinting**
  - **Source**: `github:noctalia-dev/noctalia` (`5.8.0`, `/nix/store/chiqy1b6v3bs6w306jvxi06pz13s4spz-source`)
    - `src/config/schema/config_schema_shell.cpp:459-460`: confirms `app_icon_source` (`enumField`) and `app_icon_color` (`colorSpecField`).
    - Wired via `shell/app_icon_colorization_settings.h` across `active_window_widget`, `taskbar_widget`, `tray_widget`, `workspaces_widget`, `audio_tab`, `notifications_tab`, `screen_time_tab`, `dock`/`dock_items`, `launcher_panel`, `notification_toast`, `polkit_panel`, and appearance settings registry.
    - Config migration note (`src/config/config_migrations.cpp:1359`): legacy `shell.app_icon_colorize` was replaced by per-component `colorize_icons`.
  - **Advantage over stock default**: Single shared tint role/hex for identified app icons across all shell surfaces without maintaining custom icon-pack forks.

- **[Secrets management & declarative state/persistence] Noctalia keyring-free file-based secrets (`key_source = "file"`)**
  - **Source**: `github:noctalia-dev/noctalia` (`5.8.0`, already verified) / official docs `https://docs.noctalia.dev/noctalia/configuration/secret-service/`
    - Fetched official docs (2026-12-27): "Storage master key: `[storage].key_source = "file"`" and "CalDAV passwords: `credential_source = "file"`"; docs state both subsystems support a keyring-free, file-based source for headless or declaratively provisioned setups (agenix, sops-nix, systemd credentials).
    - Consistent with verified `noctalia` `5.8.0` (`nixpkgs#noctalia`, MIT/Apache-2.0) and its declarative NixOS/HM/Hjem module surface.
  - **Advantage over stock default**: Removes Secret Service / PAM-keyring dependency for encrypted clipboard/notification/calendar storage and CalDAV credentials, enabling declarative secret provisioning via `agenix`/`sops-nix`/systemd credentials without keyring races.
  - **Caveat**: Docs note Google refresh tokens are writable credentials and always require Secret Service (not file-source). File permissions/secret injection must be managed declaratively (e.g. sops-nix/agenix) to avoid world-readable secrets.

- **[User-space configuration & wrapped-packages strategy] Noctalia read-only `flake.lock` plugin sources + `cachix` branch pinning**
  - **Source**: `github:noctalia-dev/noctalia` (official docs `https://docs.noctalia.dev/noctalia/getting-started/nixos/`) / `github:noctalia-dev/official-plugins`
    - Fetched official NixOS docs (2026-12-27): shows pinning `noctalia-plugins = { url = "github:noctalia-dev/official-plugins"; flake = false; };` and consuming as `programs.noctalia.settings.plugins.source = [{ name = "official"; kind = "path"; location = "${inputs.noctalia-plugins}"; enabled = true; }]`; docs state "Plugin versions then follow your `flake.lock`, including updates and rollbacks" and "Nix still records its revision and content hash in `flake.lock`".
    - Docs also show `noctalia.url = "github:noctalia-dev/noctalia/cachix";` with explanation "the `cachix` branch always points to the latest cached commit. Pinning to this branch guarantees you always track the latest commit that has already been cached", plus `extra-substituters = ["https://noctalia.cachix.org"]` and trusted public key.
  - **Advantage over stock default**: Deterministic, rollback-safe plugin revisions governed by `flake.lock` (no mutable git fetch at runtime) and guaranteed binary-cache hits when tracking the `cachix` branch.
  - **Caveat**: `flake = false` is required because the official plugin repo has no `flake.nix`. Pinning `cachix` trades latest-main freshness for cache certainty. Flake `nixConfig` extra-substituters/public keys are untrusted by default and require explicit user acceptance.

- **[Cross-toolkit visual parity] Noctalia `user.terminal-sequences` live OSC template**
  - **Source**: `github:noctalia-dev/noctalia` (`5.8.0`, already verified) / official docs `https://docs.noctalia.dev/noctalia/theming/app-theming/`
    - Fetched official app-theming docs (2026-12-27): confirms `[theme.templates.user.terminal-sequences]` with `input_path`, `output_path`, and `post_hook = "tee /dev/pts/[0-9]* < ~/.cache/terminal-sequences"`; sample template emits OSC 10/11/4 (0-15)/19/17/12 for foreground, background, ANSI 16, selection fg/bg, and cursor.
    - Docs recommend adding `[[ -f ~/.cache/terminal-sequences ]] && cat ~/.cache/terminal-sequences` to shell init for new terminals.
  - **Advantage over stock default**: Live-recolors already-open terminals that lack config hot-reload (e.g. foot) on Noctalia theme changes, with no daemon and no per-app reload hook beyond one `tee` post_hook.
  - **Caveat**: `tee /dev/pts/[0-9]*` can emit permission/no-such-tty noise for non-owned/stale PTYs; only affects terminals supporting OSC 4/10/11/12/17/19. Pair with shell-init `cat` for future shells (fish needs a fish-native snippet).

- **[Flake / entry-point architecture & modular directory layout] Split `pkgsBase` vs `pkgsAccel` factory + named `overlayGroups` (pattern)**
  - **Source**: `github:celesrenata/nix-flakes` (`flake.nix`, `overlays/default.nix`, rev `deec8ffe47a02872d7402f63780f0befe0903ac9`, inspected 2026-12-27)
    - Confirmed `overlays/default.nix` exports named overlay groups (`common`, `desktop`, `development`, `gaming`, `ai`).
    - Confirmed `flake.nix` defines `mkPkgs = { system, backend, groups, extraOverlays ? [] }: import inputs.nixpkgs { ... cudaSupport = (backend == "cuda"); rocmSupport = (backend == "rocm"); overlays = builtins.concatLists (map (g: overlayGroups.${g}) groups) ++ extraOverlays; };` and instantiates separate `pkgsBase` (cpu) and `pkgsAccel` (cuda) package sets (`grep` shows `pkgsBase = mkPkgs ...`, `pkgsAccel = mkPkgs ...`, `nixpkgs.pkgs = pkgsBase;`).
    - Confirmed per-host `my.profiles.*` matrix (`games/development/videoEditing/virtualization/ai/miniAi`) gates feature modules.
  - **Advantage over stock default**: Prevents heavy accelerator/AI overlays (CUDA/ROCm) from contaminating the base desktop closure and rebuilds, while keeping one declarative overlay-group registry and per-host profile matrix.
  - **Caveat**: Adopt as an architectural **pattern** only — do not import `celesrenata/nix-flakes` (personal host-specific flake with many custom overlays, old `nixpkgs-24_11` pin, and hardware-specific assumptions).

- **[Core CLI replacements] `mermaid-rs-renderer` (`mmdr`, pure Rust Mermaid renderer)**
  - **Source**: `github:1jehuang/mermaid-rs-renderer` (not in stock `nixpkgs`) + upstream `Cargo.toml` / `flake.nix`
  - **Upstream recency**: `Cargo.toml` version `0.3.1` (edition `2024`, MIT license); GitHub releases page shows latest tag `v0.3.1` (and prior `v0.3.0`/`v0.2.2`/`v0.2.1`/`v0.2.0` visible). Repo description: "A fast native Rust Mermaid diagram renderer. No browser required. 500-1000x faster than mermaid-cli."
    - `nix eval --no-write-lock-file nixpkgs#mermaid-rs-renderer` / `nixpkgs#mmdr` -> attribute missing (not packaged in local `nixpkgs`).
    - Upstream `flake.nix` (inspected via raw GitHub) is clean/minimal: inputs `nixpkgs` (`nixpkgs-unstable`) + `flake-utils`; advertises `x86_64-linux`, `aarch64-linux`, `aarch64-darwin`; builds via `rustPlatform.buildRustPackage` (`cargoLock.lockFile = ./Cargo.lock`, `doCheck = false`), exposes `packages.default`/`apps.default` (`mainProgram = "mmdr"`) and `devShells.default`; Linux buildInputs only `fontconfig`/`freetype` for runtime font discovery.
  - **Advantage over stock default**: Replaces browser/Chromium/Puppeteer-backed `mermaid-cli` rendering with a pure-Rust native binary (no Node/browser closure), materially smaller/faster for CLI/CI diagram rendering.
  - **Caveats**: Not in stock `nixpkgs` (adds a flake input or custom package). Flake advertises no `x86_64-darwin` (dropped by nixpkgs 26.11 note in flake). `doCheck = false` in upstream flake; verify diagram parity for required Mermaid subset before adopting as sole renderer.

- **[Display protocol, compositor, multi-monitor layout] `input-leap` EIS/Wayland systemd session guard pattern**
  - **Source**: `nixpkgs#input-leap` (`3.0.3`, `GPL-2.0-or-later`, `https://github.com/input-leap/input-leap`) + pattern from `github:celesrenata/nix-flakes` (`esnixi/lan-mouse.nix`)
  - **Upstream recency / local verification (Lix 2.95.4, `x86_64-linux`)**:
    - `nix eval --no-write-lock-file --json nixpkgs#input-leap` -> `input-leap-3.0.3`, `GPL-2.0-or-later`, `broken = false`; GitHub releases page shows `v3.0.3` (Jul 26, 2026).
    - `nixpkgs#lan-mouse` also exists (`0.11.0`, `https://github.com/feschber/lan-mouse`, not broken) as a newer Rust Wayland-native KVM alternative.
    - Inspected `celesrenata/nix-flakes/esnixi/lan-mouse.nix`: runs `input-leaps --no-daemon --use-ei` as a `systemd.user` service bound with `wantedBy/after/partOf = [ "graphical-session.target" ]`, `unitConfig.ConditionEnvironment = "WAYLAND_DISPLAY"`, and an `ExecStart` wrapper exporting `WAYLAND_DISPLAY`/`XDG_RUNTIME_DIR` as a belt-and-braces guard against env-import race; `Restart = "on-failure"`.
  - **Advantage over stock default**: Stock NixOS has no KVM/desk-share service wiring; the guard pattern prevents the real Wayland/EIS failure mode where a compositor restart drops the EI session while the TCP process stays alive (so `Restart=on-failure` never fires) and the KVM becomes silently dead.
  - **Caveats**: Verify `input-leap` vs `lan-mouse` against the actual compositor's libei/EIS behavior before choosing; the pattern is the reusable part. The source file hardcodes user/home/IP/fingerprint paths and opens TCP `24800` — adapt, do not copy verbatim. Prefer stock `nixpkgs` packages; no extra flake needed.

- **[Cross-toolkit visual parity] `qtengine` dual Qt5/Qt6 `QPlatformTheme` + `QProxyStyle` (single JSON config)**
  - **Source**: `github:kossLAN/qtengine` (tag `0.2.4`, `BSD-2-Clause`) / stock `nixpkgs#qtengine` (`qtengine-0.2.4`, `BSD-2-Clause`, `broken = false`)
    - `nix eval --no-write-lock-file --json nixpkgs#qtengine` -> `qtengine-0.2.4`, `BSD-2-Clause`, `broken = false`, homepage `https://github.com/kossLAN/qtengine` (nixpkgs src `refs/tags/0.2.4`).
    - Inspected upstream source (`src/qt6/common/config/configmanager.cpp`): single JSON config resolved from `QTENGINE_CONFIG` -> `$XDG_CONFIG_HOME/qtengine/config.json` -> `~/.config/qtengine/config.json` -> `XDG_CONFIG_DIRS/*/qtengine/config.json`; reads `theme.colorScheme/iconTheme/style/quickStyle/font*` and misc keys.
    - Inspected `src/qt6/plugin/platformtheme.cpp`: sets `qApp->setProperty("KDE_COLOR_SCHEME_PATH", colorScheme)`, applies `QQuickStyle::setStyle(...)` when `QT_QUICKCONTROLS2_LIB` is present, reports `StyleNames = ["qtengine"]`, and uses `KIconEngine`/`KIconLoader`.
    - Inspected `src/qt6/style/proxystyle.cpp`: wraps selected base style via `QStyleFactory::create(styleName)` (fallback `Fusion`) and implements `SH_ItemView_ActivateItemOnSingleClick` from `config.singleClickActivate`.
  - **Advantage over stock default**: Replaces split `qt5ct`/`qt6ct` configs with one JSON-driven Qt5+Qt6 platform theme/proxy-style path (KDE color scheme + icon/style/font/QuickStyle) from a real nixpkgs package.
  - **Caveat**: Requires `QT_QPA_PLATFORMTHEME=qtengine` and matching Qt5+Qt6 theme plugins; nixpkgs `mainProgram = null` (library/plugin, not a CLI).

- **[Cross-toolkit visual parity] `qtengine` leader-elected D-Bus `ConfigWatcher` (live reload)**
  - **Source**: `github:kossLAN/qtengine` (`src/qt6/common/dbus/configwatcher.{hpp,cpp}`, rev/tag context `0.2.4`)
  - **Local verification (source inspection)**:
    - Defines `org.qtengine.ConfigWatcher` service/object/interface (`/org/qtengine/ConfigWatcher`); first process registers service and exports scriptable `configChanged`, others connect to remote signal.
    - Leader uses `QFileSystemWatcher` on config file, config parent dir, and active `.colors` file (`cfg.colorScheme`) when present; 250ms single-shot `QTimer` debounce emits `configChanged`.
    - `QDBusServiceWatcher(WatchForUnregistration)` triggers `onServiceUnregistered()` to disconnect remote and `tryRegister()` for automatic leader takeover; `onFileChanged()` re-adds replaced files after 100ms.
  - **Advantage over stock default**: Gives Qt apps live config/palette reload without a per-desktop daemon; only one process holds inotify watches and others follow over session D-Bus.
  - **Caveat**: Depends on a reachable session D-Bus; file watching is skipped when bus is not connected / config path is unavailable.

- **[Cross-toolkit visual parity] `qtengine` portal-safe dialog delegation + `KIconEngine` + luminance `Qt::ColorScheme`**
  - **Source**: `github:kossLAN/qtengine` (`src/qt6/plugin/platformtheme.cpp`, rev/tag context `0.2.4`)
    - `loadDialogTheme()` delegates native dialogs via `QPlatformThemeFactory::create(dialogTheme)` but returns early when `dialogTheme` is `qtengine` or `QCoreApplication::applicationName()` starts with `xdg-desktop-portal` (prevents portal recursion); `usePlatformNativeDialog`/`createPlatformDialogHelper` forward to `mDialogTheme`.
    - `createIconEngine()` returns `new KIconEngine(iconName, KIconLoader::global())`; icon-theme changes trigger `QIconLoader::instance()->updateSystemTheme()` + `KIconLoader::global()->newIconLoader()`.
    - `colorScheme()` derives dark/light from window background luminance (`qGray(windowBackgroundGray) < 192` => `Qt::ColorScheme::Dark`, else Light) and supports `requestColorScheme()`.
  - **Advantage over stock default**: Preserves KDE-native dialogs/icons/color-scheme behavior while avoiding the common `xdg-desktop-portal` self-recursion/freeze trap and keeping dark/light detection aligned to actual palette luminance.
  - **Caveat**: Portal safety is name-based (`xdg-desktop-portal*`) and dialog delegation depends on the selected `dialogTheme` plugin being installed.

- **[User-space configuration & wrapped-packages strategy] `qtengine` dual NixOS/Hjem modules & split Qt6/Qt5 multi-output derivation**
  - **Source**: `github:kossLAN/qtengine` (`flake.nix`, `nix/module.nix`, `nix/hjem.nix`, `nix/options.nix`, `nix/default.nix`, rev `689c1807e40cabf3fa2f1dbff25c630825654dc4`)
    - `nix flake metadata --no-write-lock-file --json github:kossLAN/qtengine` -> exit `0` (no `nixConfig`/extra-substituters; store path `/nix/store/97jc7b6zzl9mxicbjyvag3vgkln366p4-source`).
    - Inspected `flake.nix`: exports `nixosModules.default`, `hjemModules.default`, and `packages.*.qtengine`.
    - Inspected `nix/module.nix` + `nix/hjem.nix`: both consume shared typed `nix/options.nix` (`pkgs.formats.json` submodule schema), set `QT_QPA_PLATFORMTHEME=qtengine`, install both `default` and `default.qt5`, and generate `qtengine/config.json`.
    - Inspected `nix/default.nix`: `outputs = [ "out" "qt5" ]`; `buildInputs` contain Qt6/KF6 only; Qt5/KF5 paths are passed via explicit `cmakeFlags` (`libsForQt5.*`, `QT5_PLUGINDIR`, Qt5/KF5 `*Config` dirs) to avoid cross-major Qt input pollution.
  - **Advantage over stock default**: Provides a clean declarative NixOS/Hjem integration path and a split Qt5/Qt6 build layout, avoiding hand-written JSON/env wiring and mixed Qt-major dependency contamination.
  - **Caveat**: Upstream flake's own `nix/default.nix` version string is `0.2.3` while tagged/nixpkgs package is `0.2.4` (minor packaging drift); Hjem module uses `environment.sessionVariables` and assumes Hjem's package/file wiring.

- **[Networking, Wi-Fi, DNS, firewall, Bluetooth] `blocky` DNS sinkhole + DoH/DoT upstreams (`services.blocky`)**
  - **Source**: Stock `nixpkgs#blocky` (`0.38.0`, `Apache-2.0`, `https://0xerr0r.github.io/blocky`) + `nixos/modules/services/networking/blocky.nix`
    - `nix eval --no-write-lock-file --json --apply 'p: {name=p.name or null; version=p.version or null; broken=p.meta.broken or false; license=(let l=p.meta.license or null; in if builtins.isList l then map (x: x.spdxId or "unknown") l else if l==null then null else (l.spdxId or "unknown")); homepage=p.meta.homepage or null; mainProgram=p.meta.mainProgram or null;}' nixpkgs#blocky` -> `{"broken":false,"homepage":"https://0xerr0r.github.io/blocky","license":"Apache-2.0","mainProgram":"blocky","name":"blocky-0.38.0","version":"0.38.0"}`.
    - Inspected `nixos/modules/services/networking/blocky.nix`: exposes `services.blocky.{enable,package,enableConfigCheck,settings}` (YAML via `pkgs.formats.yaml`); build-time validates config (`blocky --config ... validate`, default `enableConfigCheck = true`); runs hardened `DynamicUser` systemd service (`CAP_NET_BIND_SERVICE` ambient/bounding, `ProtectSystem=strict`, `MemoryDenyWriteExecute`, restricted syscalls/address families/namespaces, `before = [ "nss-lookup.target" ]`).
  - **Upstream recency**: GitHub releases latest redirect observed to `v0.39.0` (`https://github.com/0xERR0R/blocky/releases/tag/v0.39.0`); local nixpkgs packages `0.38.0` (slightly behind but present/working).
  - **Advantage over stock default**: Stock NixOS DNS defaults (systemd-resolved/dnsmasq/unbound) do not provide declarative ad/malware domain sinkholing; Blocky adds declarative denylist groups + encrypted DoH/DoT/plain upstreams, per-client groups, Prometheus metrics/API/UI, and no-database runtime from stock nixpkgs.
  - **Caveats**: Binds privileged DNS ports/capabilities per config; nixpkgs version lags upstream (`0.38.0` vs `v0.39.0` at check time); query logging/backends add state/surface area if enabled.

- **[Unified theming engine & single-source-of-truth color palette] `matugen` (`InioX/matugen`, v4.2.0)**
  - **Source**: Stock `nixpkgs#matugen` (`4.2.0`, `GPL-2.0-or-later`, `https://github.com/InioX/matugen`) + upstream flake `github:InioX/matugen`
  - **Upstream recency**: git tag `v4.2.0` = `ef0a0820f486920bbdb6705246ad11edd2a47a86`; upstream `HEAD` = `6c697b8ca0c6fb4f024131cfbc3079a12b63082e` (active, commits after 4.2.0; nixpkgs tracks latest release).
    - `nix eval --no-write-lock-file --json nixpkgs#matugen.version` -> `"4.2.0"`; meta -> `desc="Material you color generation tool"`, `license=GPL-2.0-or-later`, `broken=false`, `mainProgram="matugen"`, `homepage=https://github.com/InioX/matugen`, changelog `.../v4.2.0/CHANGELOG.md`.
    - `pkgs/by-name/ma/matugen/package.nix`: `rustPlatform.buildRustPackage`, src `InioX/matugen` tag `v4.2.0` (`sha256-VbzUY/0Q44vNYa+HB5qpctSpVsnPB+aYsFsx77Ggc7e=`).
    - Upstream flake (`v4.2.0`) exports `packages.default`, `devShells.default`, and `nixosModules.{matugen,default}` (`module.nix`).
    - Verified source features (v4.2.0): `Cargo.toml` enables `jxl-image` by default (`jxl-oxide` 0.12.5 + `image` feature) and `sha2` 0.10.9; `src/util/arguments.rs` exposes `--contrast`, `--mode`, `--type` (default `scheme-tonal-spot`), `--prefer`, `--source-color-index`, `--include-image-in-json`, `--import-json(_string)`, `--continue-on-error`; `src/smart_scheme.rs` implements `scheme-smart`/auto mode (128x128 colorfulness thresholds 6/20/70 -> Monochrome/Neutral/TonalSpot/Vibrant, 1x1 Lanczos3 HCT tone `>60.0` => Light else Dark) with tests; `src/color/base16.rs` implements `WalBackend` + Material You/base16 generation (gray ramp + hue-dragged accents); `src/cache.rs` + `src/template.rs` implement SHA-256 cache and `colors_to_compare`/`{{closest_color}}` nearest-match rendering.
    - Upstream `module.nix` (flake) builds declarative theme package (`--contrast/--lightness-dark/--lightness-light/--source-color-index/--type/--mode/--json`) and exposes `programs.matugen.theme.files` and `programs.matugen.theme.colors` (JSON-extracted) plus template/config options.
  - **Advantage over stock default**: Stock NixOS has no wallpaper/source-color Material You + base16 generator with declarative template rendering, caching, and theme artifact export; matugen provides this from a real packaged CLI (and an upstream flake NixOS module) versus ad-hoc static palettes/scripts.
  - **Caveats**: Prefer stock `nixpkgs#matugen` package for zero extra flake input; upstream flake module is separate (`nixosModules.matugen`) and uses flake package path (`matugen.packages.${system}.default`) — evaluate module/API fit during selection. License is `GPL-2.0-or-later` (fine, but note). `matugen-parser` is not a standalone package/crate in v4.2.0 source; treat parser internals as implementation details.

- **[Status bar, notification daemon, application launcher, OSD] Quickshell scoped `withModules` Qt6/KDE QML closure (upstream flake packaging)**
  - **Source**: `github:quickshell-mirror/quickshell` (`default.nix`, `flake.nix`) + local `nixpkgs#quickshell` (`0.3.2`)
  - **Upstream recency**: `quickshell-mirror/quickshell` `main` flake inspected (2026-12-27); local `nixpkgs#quickshell` is `0.3.2` (`LGPL-3.0-only`, `broken = false`).
    - `nix eval --no-write-lock-file --json nixpkgs#quickshell --apply 'p: {name=p.name or null; version=p.version or null; hasWithModules = builtins.hasAttr "withModules" p;}'` -> `{"hasWithModules":false,"name":"quickshell-0.3.2","version":"0.3.2"}`.
    - Fetched upstream `flake.nix`: exports `packages.*.quickshell/default` via `overlay.nix` -> `callPackage ./default.nix`.
    - Fetched upstream `default.nix`: confirms `passthru.withModules = modules: wrapper.overrideAttrs (prev: { buildInputs = prev.buildInputs ++ modules; });` (wrapper over unwrapped package).
  - **Advantage over stock default**: Allows composing a Quickshell package with only required Qt6/KDE QML modules (e.g. `kirigami`, `syntax-highlighting`, `qt5compat`, `qtmultimedia`, `qtsvg`, `qtwayland`) instead of installing broad Plasma desktop packages, keeping the QML runtime closure scoped.
    - `withModules` is present in upstream quickshell flake packaging but **not** exposed by stock `nixpkgs#quickshell` (`0.3.2`); using it requires the quickshell flake/package (extra input) or equivalent local wrapper.
    - Still pulls Qt6/QML module closures; prefer only when a Quickshell-based shell is selected over the already-verified zero-Qt `noctalia`.

- **[Status bar, notification daemon, application launcher, OSD] Vicinae HM module layered config (`VICINAE_OVERRIDES` + `settingOverrides` + `disabledModules`)**
  - **Source**: `github:vicinaehq/vicinae` (`nix/home-manager-module.nix`, rev `fb4934cdb1c563474922fd84aa406a8da1ac27dc`, `2026-12-25`)
  - **Upstream recency**: Vicinae `v0.31.2` / rev `fb4934c...` (`2026-12-25 23:09:01 UTC`, actively maintained); flake exports `homeManagerModules.default`.
    - Fetched `nix/home-manager-module.nix`: `disabledModules = ["programs/vicinae"];` and backward-compat `mkRenamedOptionModule` from `services.vicinae.*`.
    - Confirms declarative settings (`jsonFormat.generate "vicinae-settings.json"`) merged as first override, then user `settingOverrides` paths; wrapper sets `VICINAE_OVERRIDES` to colon-joined override list via `wrapProgram`.
    - Confirms `localAI.enable` default auto-detects `settings.providers.dictation.preferences.model` prefixed `local:` (with warning when `package` is overridden), Soulver/Numen backend assertions, and Firefox/Chrome native messaging host wiring (`programs.firefox.nativeMessagingHosts` / `programs.google-chrome.nativeMessagingHosts`).
    - Local `nixpkgs#vicinae` is `0.31.2` (`GPL-3.0-or-later`, `broken = false`); stock `nixpkgs` has no NixOS module under `nixos/modules/` (checked), while upstream flake provides NixOS+HM modules.
  - **Advantage over stock default**: Provides a declarative HM integration for Vicinae with layered runtime config (Nix-generated settings + secret/imperative override files) and clean replacement of conflicting stock module wiring, avoiding manual wrapper scripting.
    - Uses `disabledModules = ["programs/vicinae"]` (works when importing the flake HM module, but is an explicit module override).
    - `localAI`/Soulver backend selection is ignored for custom `package` overrides (module warns/asserts accordingly); Vicinae remains a heavy Qt6/Node/whisper closure (already noted in earlier verified entry).

- **[User-space configuration & wrapped-packages strategy] Vicinae extension builders (`mkVicinaeExtension` / `mkRayCastExtension`)**
  - **Source**: `github:vicinaehq/vicinae` (`nix/mkVicinaeExtension.nix`, `nix/mkRayCastExtension.nix`, `flake.nix`, rev `fb4934cdb1c563474922fd84aa406a8da1ac27dc`, `2026-12-25`)
  - **Upstream recency**: Vicinae `v0.31.2` / rev `fb4934c...` (`2026-12-25 23:09:01 UTC`, actively maintained).
    - Fetched `nix/mkRayCastExtension.nix`: `lib.extendMkDerivation` over `buildNpmPackage` with `importNpmLock`/`importNpmLock.npmConfigHook`; defaults `src` to `fetchFromGitHub raycast/extensions` + `sparseCheckout = ["/extensions/${name}"]` and installs built extension from `$HOME/.config/raycast/extensions/*`.
    - Fetched `nix/mkVicinaeExtension.nix`: `lib.extendMkDerivation` over `buildNpmPackage` with `importNpmLock`/`importNpmLock.npmConfigHook`; builds via `npm run build -- --out=$out` and sets `dontNpmInstall = true` by default.
    - Flake exports confirmed (`github:vicinaehq/vicinae#lib` systems include `x86_64-linux`): `lib.<system>.mkVicinaeExtension`, `lib.<system>.mkRayCastExtension`, `lib.<system>.withSoulver`; overlay also exports `mkVicinaeExtension`/`mkRayCastExtension`.
  - **Advantage over stock default**: Stock `nixpkgs` has no declarative builder for Vicinae/Raycast extensions; these helpers package single extensions from source/lockfiles (including sparse checkout of one Raycast extension directory) without imperative store installs or cloning the full monorepo manually.
  - **Caveats**: Available via Vicinae flake `lib`/overlay (extra flake input), not stock `nixpkgs`. `mkRayCastExtension` assumes Raycast extension repo layout/output path conventions; both rely on npm lock/build scripts of the target extension.

- **[System security, sandboxing, service hardening] Vicinae NixOS input-server wrapper (`security.wrappers.vicinae-input-server`)**
  - **Source**: `github:vicinaehq/vicinae` (`nix/nixos-module.nix`, rev `fb4934cdb1c563474922fd84aa406a8da1ac27dc`, `2026-12-25`)
  - **Upstream recency**: Same Vicinae `v0.31.2` / rev `fb4934c...` (`2026-12-25 23:09:01 UTC`); flake exports `nixosModules.default`.
    - Fetched `nix/nixos-module.nix`: option `programs.vicinae.input-server.enable` defaults to `true`; option `programs.vicinae.input-server.package` defaults to flake package; when enabled sets `security.wrappers.vicinae-input-server = { source = "${cfg.package}/libexec/vicinae/vicinae-input-server"; capabilities = "cap_dac_override+ep"; owner = "root"; group = "root"; };`.
    - Stock `nixpkgs` has no `vicinae` NixOS module (checked); local `nixpkgs#vicinae` exists (`0.31.2`) but module wiring is flake-provided.
  - **Advantage over stock default**: Separates privileged uinput/input-injection helper from the main Vicinae launcher process, allowing paste/snippet injection via a dedicated wrapped binary instead of running the whole GUI daemon with elevated privileges.
  - **Caveats**: Capability is broad (`cap_dac_override+ep`, bypasses DAC checks) rather than minimally scoped to a device group/capability set; security benefit depends on keeping the main daemon unprivileged. Module comes from Vicinae flake (extra input / module override surface).

- **[Privilege escalation & core system utilities] `run0-sudo-shim` (SUID-free `sudo`→`run0` shim; prefer stock `security.run0.sudo-shim`)**
  - **Source**: Stock `nixpkgs#run0-sudo-shim` (`1.4.2`, `BSD-3-Clause`, `mainProgram = "sudo"`, `broken = false`) & `github:LordGrimmauld/run0-sudo-shim` (`BSD-3-Clause`).
    - `nix eval --no-write-lock-file --json nixpkgs#run0-sudo-shim.meta --apply ...` -> `run0-sudo-shim-1.4.2`, license `BSD-3-Clause`, `mainProgram = "sudo"`.
    - Inspected local `nixos/modules/security/run0.nix`: stock NixOS already exposes `security.run0.sudo-shim.{enable,package}` (`mkPackageOption pkgs "run0-sudo-shim"`), asserts it cannot be enabled alongside `security.sudo`/`security.sudo-rs`, and adds the package to `environment.systemPackages` when enabled.
    - Upstream flake `flake.nix` (`github:LordGrimmauld/run0-sudo-shim`) confirms Rust build pins `RUN0`/`POLKIT_STDIN_AGENT`/`TRUE` store paths, installs `sudo` symlink + manpage + bash/fish/zsh completions, and exports `nixosModules.default` + overlay + VM test.
  - **Advantage over stock default**: Replaces SUID-root `sudo` with an unprivileged translator to systemd `run0` (Polkit-mediated), reducing privileged attack surface while preserving `sudo` CLI compatibility for legacy tools.
  - **Caveat**: Do **not** adopt the third-party flake module when using stock NixOS; prefer stock `security.run0.enable = true; security.run0.sudo-shim.enable = true;` (and keep `security.sudo.enable = false`). Upstream shim still warns/blocks unsafe/unsupported flags by design (`-e/--edit`, `--chroot`, timestamp reset flags, bare `-E` blocklist behavior).

- **[Privilege escalation & core system utilities] `sudo-rs` (`security.sudo-rs`)**
  - **Source**: Stock `nixpkgs#sudo-rs` (`0.2.16`, `https://github.com/trifectatechfoundation/sudo-rs`) + `nixos/modules/security/sudo-rs.nix`.
    - `nix eval --no-write-lock-file --json nixpkgs#sudo-rs.meta --apply ...` -> `sudo-rs-0.2.16`, `mainProgram = "sudo"`, `broken = false`.
    - Inspected `nixos/modules/security/sudo-rs.nix`: exposes `security.sudo-rs.{enable,package,wheelNeedsPassword,execWheelOnly,configFile,extraRules,...}` with structured rule typing (users/groups/commands/options/runAs) and default wheel/root rules.
  - **Advantage over stock default**: Memory-safe Rust reimplementation of `sudo`/`su` with declarative NixOS integration; reduces memory-corruption attack surface vs C `sudo` while keeping familiar privilege-escalation UX.
  - **Caveat**: Not bit-for-bit behavior-compatible with all C `sudo`/sudoers edge cases; evaluate policy needs before replacing stock `sudo` (or prefer `run0` path where compatibility allows).

- **[Core CLI replacements] `programs.ripgrep.arguments` declarative `ripgreprc` (Home Manager)**
  - **Source**: `github:nix-community/home-manager` (`modules/programs/ripgrep.nix`, MIT-licensed project).
  - **Upstream/local verification**:
    - Fetched `https://raw.githubusercontent.com/nix-community/home-manager/master/modules/programs/ripgrep.nix` (2026-12-27): option `programs.ripgrep.arguments` (`listOf str`, default `[]`) writes `${config.xdg.configHome}/ripgrep/ripgreprc` and exports `RIPGREP_CONFIG_PATH` only when arguments are non-empty; also supports `programs.ripgrep.{enable,package}`.
    - `nixpkgs#ripgrep` -> `16.0.0` (`broken = false`).
  - **Advantage over stock default**: Declarative, reproducible global ripgrep defaults (e.g. `--smart-case`, `--hidden`) applied consistently across shells/editors/scripts that honor `RIPGREP_CONFIG_PATH`, avoiding brittle shell aliases.
  - **Caveat**: Home Manager-specific (not a NixOS module); only useful when ripgrep is managed through HM.

- **[Typography stack] NixOS `fonts.fontconfig.aliases.<family>` typed fallback/substitution chains**
  - **Source**: Stock NixOS module `nixos/modules/config/fonts/fontconfig.nix` (`fonts.fontconfig.aliases`).
  - **Local verification (Lix 2.95.4, `x86_64-linux`, `nixpkgs` `/nix/store/vzkbnn5hywb0bk16s7r0jfx8sss83qc8-rpkm9j64qn0h6fcbfliaka183bi45abn-source`)**:
    - Module defines `fonts.fontconfig.aliases` as `attrsOf (submodule { binding = enum ["same" "weak" "strong"] (default "same"); prefer/accept/default = listOf str; })` with example (`"Helvetica".default = ["FreeSans"]`).
    - Generates `fc-53-user-aliases.conf` (`pkgs.writeText`) with `<alias binding="...">` + `<prefer>/<accept>/<default>` blocks; links it into conf dir as `53-user-aliases.conf` and exposes it in `security.apparmor.includes."abstractions/fonts"`.
  - **Advantage over stock default**: Typed, declarative font fallback/substitution (checked binding enum + structured lists) is cleaner and less error-prone than hand-written XML in `fonts.fontconfig.localConf` / ad-hoc conf files; composes with the module's priority pipeline.
  - **Caveat**: This is a stock NixOS module mechanism (not a new package); actual benefit depends on choosing real font families and avoiding over-broad aliases.

- **[Privilege escalation & core system utilities] Upstream NixOS `security.run0` module (`sudo-shim` + `persistentAuth`)**
  - **Source**: Stock `nixpkgs` NixOS module `nixos/modules/security/run0.nix` (`pkgs.path` resolved to `/nix/store/ag0zj82rk55l3r28zvx98dyx9lnzrza2-source`, `nixpkgs-unstable`); `nixpkgs#run0-sudo-shim` present (`builtins.hasAttr "run0-sudo-shim" pkgs` -> `true`).
    - `nix eval --impure --json --expr 'let pkgs = import <nixpkgs> {}; eval = import (pkgs.path + "/nixos/lib/eval-config.nix") { modules = [ ({...}: { nixpkgs.hostPlatform = "x86_64-linux"; boot.loader.grub.enable = false; fileSystems."/".device = "/dev/null"; system.stateVersion = "26.05"; }) ]; }; in builtins.attrNames eval.options.security.run0'` -> `["enable","enableSudoAlias","persistentAuth","sudo-shim","wheelNeedsPassword"]`.
    - Inspected `nixos/modules/security/run0.nix`: `persistentAuth.{enable,enableRemote}` emits `AUTH_ADMIN_KEEP` Polkit rule for `org.freedesktop.systemd1.manage-units` (remote gated by `subject.local`); `wheelNeedsPassword = false` emits `polkit.Result.YES` for wheel; `sudo-shim.enable` installs `pkgs.run0-sudo-shim` and asserts mutual exclusion with `security.sudo` / `security.sudo-rs`; `enableSudoAlias` is aliased to `sudo-shim.enable`; module sets `security.polkit.enable = true`.
  - **Advantage over stock default**: Replaces setuid `sudo`/`sudo-rs` with systemd `run0` + Polkit (no setuid escalation binary) and offers declarative persistent-auth / wheel-password knobs from stock `nixpkgs` with zero extra flake inputs.
  - **Caveats**: Polkit rule matches `org.freedesktop.systemd1.manage-units` broadly (not scoped solely to `run0` invocations); `persistentAuth` timeout is controlled via `security.polkit.settings.Polkitd.ExpirationSeconds` (not a run0-specific option).

- **[Cross-toolkit visual parity] `firefox-gnome-theme` (`rafaelmardojai/firefox-gnome-theme`)**
  - **Source**: Stock `nixpkgs#firefox-gnome-theme` (`157.1`, `Unlicense`, `broken = false`, maintainer `nekowinston`) / upstream `https://github.com/rafaelmardojai/firefox-gnome-theme`.
  - **Upstream recency**: Latest release `v157.1` (`2026-10-12`); repo pushed `2026-12-21`, not archived, `Unlicense`.
    - `nix eval --no-write-lock-file --json nixpkgs#firefox-gnome-theme.version` -> `"157.1"`.
    - `nix eval --no-write-lock-file --json nixpkgs#firefox-gnome-theme.meta ...` -> `Unlicense`, `broken = false`, homepage `https://github.com/rafaelmardojai/firefox-gnome-theme`.
    - GitHub API confirmed `tag_name=v157.1`, `published_at=2026-10-12T14:18:57Z`, `pushed_at=2026-12-21T03:29:10Z`, `archived=false`.
  - **Advantage over stock default**: Ports libadwaita geometry/radius/menu shadows/motion (`prefers-reduced-motion`) and contrast-safe adaptive accent handling via CSS `oklab()` to Firefox `userChrome.css`/`userContent.css`, giving GTK/libadwaita visual parity that stock Firefox lacks.
  - **Caveats**: Requires `toolkit.legacyUserProfileCustomizations.stylesheets=true` and `svg.context-properties.content.enabled=true` plus declarative profile chrome wiring (e.g. HM `programs.firefox.profiles.*.userChrome`/`userContent` or symlinked `chrome/` dir); tracks Firefox major releases (nixpkgs version matches upstream). Optional `scripts/autothemer.sh` is fragile shell parsing — do not use. No NixOS module; package provides theme files.
- **[GPU/graphics stack baseline options] Intel iGPU + NVIDIA dGPU (hybrid laptop) — local nixpkgs verification**
  - **Source**: Stock NixOS modules `nixos/modules/hardware/graphics.nix` and `nixos/modules/hardware/video/nvidia.nix` in pinned nixpkgs (`/nix/store/zimbf2mqc7ky8x7z0mj9m8idm3m0pv9s-source`, `nixpkgs-unstable` lineage used by this flake); hardware ground truth: Intel Raptor Lake-P UHD + NVIDIA GA107BM RTX 3050 6GB Laptop (`state/HARDWARE.md`).
  - **Local verification (Lix, `x86_64-linux`)**:
    - `hardware.graphics` module exists (`nixos/modules/hardware/graphics.nix`): options include `hardware.graphics.enable` (default true via module shape), `hardware.graphics.enable32Bit`, `hardware.graphics.extraPackages`/`extraPackages32`, `hardware.graphics.package` (defaults to `pkgs.mesa`) / `package32` (`pkgs.pkgsi686Linux.mesa`).
    - `hardware.nvidia` module exists (`nixos/modules/hardware/video/nvidia.nix`): `nvidiaEnabled = lib.elem "nvidia" config.services.xserver.videoDrivers`; module enables graphics + nvidia userspace when `cfg.enabled` (nvidia in videoDrivers or datacenter). Key options present: `modesetting.enable` (default `lib.versionAtLeast cfg.package.version "535"`), `open` (null for >=560, false for <560; **must be set explicitly on >=560**), `package` (default `config.boot.kernelPackages.nvidiaPackages.${config.hardware.nvidia.branch}`), `nvidiaSettings` (default true), `videoAcceleration` (default true), `powerManagement.enable`/`finegrained`/`kernelSuspendNotifier`, `dynamicBoost.enable`, `prime.{sync,offload,reverseSync}.enable`, `prime.offload.enableOffloadCmd`/`offloadCmdMainProgram` (default `nvidia-offload`), `prime.{nvidiaBusId,intelBusId,amdgpuBusId}` (busID string type).
    - PRIME assertions: offload requires nvidia>=435.21; bus IDs required when PRIME enabled; reverseSync+amdgpu requires >=470; cannot mix Intel+AMD iGPU IDs.
    - `nvidiaPackages` branches present (x86_64-linux eval): `beta, bleeding_edge, dc, dc_570, dc_580, dc_590, latest, legacy_340, legacy_390, legacy_470, legacy_535, legacy_580, new_feature, production, stable, vulkan_beta`.
    - Package names exist in nixpkgs (`x86_64-linux`, allowUnfree for eval): `intel-media-driver`, `intel-vaapi-driver`, `vpl-gpu-rt`, `libva`, `libva-vdpau-driver`, `nvidia-vaapi-driver`, `mesa`, `intel-compute-runtime`.
  - **Decision points (NOT chosen/enabled)**: open vs proprietary kernel module for GA107 (Ampere supports open; option requires explicit choice on >=560); PRIME mode (offload recommended for laptops but not selected); bus IDs not captured; VAAPI stack choice (Intel iHD vs NVIDIA VA-API bridge) not selected; powerManagement/finegrained/RTD3 policy not selected.
  - **Caveat**: No GPU config enabled in repo; enabling requires real PCI bus IDs (`lspci`) and a deliberate open-module/power policy decision. `nvidia-vaapi-driver`/NVIDIA VAAPI has known compositor/driver caveats — verify before use.

- **[Power management / thermals baseline (Intel laptop)] `power-profiles-daemon` + `thermald` + `upower` (stock NixOS)**
  - **Source**: Stock NixOS modules `nixos/modules/services/hardware/power-profiles-daemon.nix`, `nixos/modules/services/hardware/thermald.nix`, `nixos/modules/services/hardware/upower.nix`, `nixos/modules/services/hardware/tlp.nix`, `nixos/modules/services/hardware/auto-cpufreq.nix`, `nixos/modules/services/hardware/tuned.nix` in pinned nixpkgs (`/nix/store/5q9z4gxizaxcifgzyvg7nzccqi2chxm5-source`).
  - **Local verification (Lix, `x86_64-linux`)**:
    - `services.power-profiles-daemon.enable`/`package` exist; module asserts `!config.services.tlp.enable` and `!config.services.auto-cpufreq.enable` when enabled.
    - `services.tlp.enable`/`settings`/`pd.{enable,package}` exist; asserts cannot combine with `config.powerManagement.scsiLinkPolicy`; `tlp.pd` asserts it cannot be enabled with `services.power-profiles-daemon.enable` or `services.tuned.ppdSupport`.
    - `services.auto-cpufreq.enable`/`settings` exist (no explicit conflict assertion in module, but PPD asserts against it).
    - `services.tuned` exists and conflicts with auto-cpufreq/power-profiles-daemon/tlp by settings (`ppdSupport`/module behavior); tlp pd also blocks tuned.ppdSupport.
    - `services.thermald.{enable,debug,ignoreCpuidCheck,configFile,package}` exist; defaults to `--adaptive` when `configFile == null`; no conflict with PPD/TLP/auto-cpufreq.
    - `services.upower.{enable,package,enableWattsUpPro,noPollBatteries,ignoreLid,...}` exists (default disabled).
  - **Chosen minimal baseline (implemented)**: `modules/nixos/core/power.nix` enables `services.thermald`, `services.power-profiles-daemon`, and `services.upower`; TLP/auto-cpufreq/tuned intentionally not enabled (conflict matrix above). Exported as `flake.nixosModules.power`.
  - **Caveat**: This is a safe laptop baseline, not a tuned policy. Battery charge thresholds, CPU governor forcing, powertop autotune, and TLP-vs-PPD choice remain host/user policy decisions; thermald `--adaptive` relies on platform DPTF/thermald support (appropriate for Intel Raptor Lake-P).

- **[Essential GUI apps — Video/media player gap closure] `mpv`**
  - **Source**: Stock `nixpkgs#mpv` (`0.42.0`, `broken = false`, `mainProgram = "mpv"`).
  - **Local verification**: Verified via local `nixpkgs` and wired into `modules/nixos/desktop/gui.nix` alongside `luciole` (`1.3.0`), `sioyek` (`2.0.0-unstable-2026-11-04`), `qview` (`7.1`), `mission-center` (`1.2.0`), and `zen-browser` (flake input).
  - **Advantage over stock default**: Wayland-friendly, minimal-dependency video/media player closing the media player coverage gap.
