{ inputs, ... }: {
  flake.modules.homeManager.quiet-md =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      quietPrefs = "${config.xdg.dataHome}/quiet-md/settings/preferences.json";
    in
    {
      home.packages = [ inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.quiet-md ];

      home.activation.quietMdConfigurePreferences = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        prefs="${quietPrefs}"
        mkdir -p "$(dirname "$prefs")"

        desired='{
          "usage_stats": false,
          "crash_reports": false,
          "close_to_tray": false
        }'

        if [ -f "$prefs" ]; then
          tmp="$(mktemp)"
          if ${lib.getExe pkgs.jq} -c --argjson desired "$desired" '. * $desired' "$prefs" > "$tmp"; then
            mv "$tmp" "$prefs"
          else
            rm -f "$tmp"
          fi
        else
          printf '%s\n' "$desired" > "$prefs"
        fi
      '';
    };
}
