# Terminal theming from SSoT (`config.theme`).
# - kmscon: owned by Stylix NixOS target (`stylix.targets.kmscon`).
# - Ghostty: no NixOS module in nixpkgs; emit SSoT config without hardcoded values.
{
  config,
  ...
}:
let
  cfg = config.theme;
  p = cfg.palette;
  ansiPalette = [
    p.base00 # 0  black
    p.base08 # 1  red
    p.base0B # 2  green
    p.base0A # 3  yellow
    p.base0D # 4  blue
    p.base0E # 5  magenta
    p.base0C # 6  cyan
    p.base05 # 7  white
    p.base03 # 8  bright black
    p.base08 # 9  bright red
    p.base0B # 10 bright green
    p.base0A # 11 bright yellow
    p.base0D # 12 bright blue
    p.base0E # 13 bright magenta
    p.base0C # 14 bright cyan
    p.base07 # 15 bright white
  ];
  paletteLines = builtins.concatStringsSep "\n" (
    builtins.genList (i: "palette = ${toString i}=${builtins.elemAt ansiPalette i}") (
      builtins.length ansiPalette
    )
  );
in
{
  stylix.targets.kmscon.enable = true;

  environment.etc."ghostty/config".text = ''
    font-family = ${cfg.fonts.mono.name}
    font-size = ${toString cfg.fonts.terminalSize}
    background-opacity = ${toString cfg.opacity.terminal}

    background = ${p.base00}
    foreground = ${p.base05}
    cursor-color = ${p.base05}
    selection-background = ${p.base02}
    selection-foreground = ${p.base05}

    ${paletteLines}
  '';
}
