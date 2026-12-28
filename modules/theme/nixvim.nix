# Editor (Nixvim) theming from SSoT (`config.theme`).
# Emits a pure Lua base16 palette module consumed by Nixvim's colorscheme config
# without hardcoded hex values or extra flake inputs.
{
  config,
  lib,
  ...
}:
let
  cfg = config.theme;
  p = cfg.palette;
  entries = lib.concatStringsSep "\n" (lib.mapAttrsToList (k: v: "  ${k} = \"${v}\",") p);
in
{
  environment.etc."nvim/base16.lua".text = ''
    -- Generated from SSoT theme: ${cfg.scheme} (${cfg.polarity})
    return {
    ${entries}
    }
  '';
}
