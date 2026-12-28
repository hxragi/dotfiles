# Umbriel Wayland compositor (stock NixOS module: programs.umbriel).
# Outputs/layout are calibrated from state/HARDWARE.md:
# - DP-1 (Xiaomi Mi Monitor, 530x290mm, 92.61 PPI): 1920x1080@144.106, scale 1.0, primary at 0,0.
# - eDP-1 (AUO 0xAF90, 340x190mm, 143.66 PPI): 1920x1080@144.149, scale 1.25, left of DP-1 at -1536,0.
# VRR is supported on both but kept disabled by default (stability-first; enable per-output after verification).
{
  config,
  lib,
  pkgs,
  ...
}:
let
  defaultConfig = builtins.readFile "${config.programs.umbriel.package}/share/umbriel/config.toml";
  patchedDefaultConfig = builtins.toFile "umbriel-default-patched.toml" (
    builtins.replaceStrings
      [
        ''"Mod+Shift+Space" = { action = "window-move-to-scratchpad", repeat = false }''
        ''"Mod+Space" = "scratchpad-toggle"''
        ''"Mod+Ctrl+Space" = { action = "window-restore-from-scratchpad", repeat = false }''
        ''"Mod+Return" = { action = "spawn kitty", repeat = false }''
      ]
      [
        ''"Mod+Shift+S" = { action = "window-move-to-scratchpad", repeat = false }''
        ''"Mod+S" = "scratchpad-toggle"''
        ''"Mod+Ctrl+S" = { action = "window-restore-from-scratchpad", repeat = false }''
        ''"Mod+Return" = { action = "spawn ghostty", repeat = false }''
      ]
      defaultConfig
  );

  umbrielConfig = pkgs.writeText "umbriel-config.toml" ''
    # Base keybinds/rules/effects from packaged Umbriel default config.
    # Scratchpad binds remapped off Mod+Space to avoid conflict with XKB grp:win_space_toggle.
    [include]
    files = ["${patchedDefaultConfig}"]

    [input.keyboard]
    layout = "us,ru"
    options = "grp:win_space_toggle"

    # Output layout (machine-specific; names/modes from `umbriel outputs`).
    [output.DP-1]
    mode = "1920x1080@144.106"
    position = [0, 0]
    scale = 1.0
    vrr = "disabled"

    [output.eDP-1]
    mode = "1920x1080@144.149"
    position = [-1536, 0]
    scale = 1.25
    vrr = "disabled"

    [keybinds]
    "Mod+C" = { action = "spawn noctalia msg panel-toggle launcher", repeat = false }
  '';
in
{
  programs.umbriel.enable = true;

  # Declarative system config; the user service is pointed at it below.
  environment.etc."umbriel/config.toml".source = umbrielConfig;

  # Stock module starts `umbriel` with no -c flag (default ~/.config/umbriel/config.toml).
  # Point the session service at the declarative config.
  # Clear the packaged ExecStart first; systemd rejects duplicate ExecStart for non-oneshot units.
  systemd.user.services.umbriel.serviceConfig.ExecStart = lib.mkForce [
    ""
    "${lib.getExe config.programs.umbriel.package} -c /etc/umbriel/config.toml"
  ];

  # Portals (verified against local nixpkgs stock module):
  # - programs.umbriel wires xdg-desktop-portal-umbriel (ScreenCast, Screenshot,
  #   InputCapture, GlobalShortcuts; UseIn=umbriel) and its packaged umbriel-portals.conf
  #   (default=umbriel;gtk, FileChooser=luciole;gtk).
  # - wayland-session.nix (imported by stock module, enableWlrPortal=false) adds
  #   xdg-desktop-portal-gtk as the minimal fallback; no wlr/gnome/kde portals.
  # Evaluated minimal set: extraPortals=[xdg-desktop-portal-umbriel xdg-desktop-portal-gtk].
  xdg.portal.xdgOpenUsePortal = true;
}
