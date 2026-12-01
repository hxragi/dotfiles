{
  config,
  lib,
  pkgs,
  ...
}:
let
  heliumPrefs = "${config.xdg.configHome}/net.imput.helium/Default/Preferences";
in
{
  programs.helium = {
    enable = true;
    package = pkgs.helium;
    flags = [
      "--disable-features=NtpSimplification,BookmarkBar,Translate,MediaRouter"
    ];
  };

  home.activation.heliumDisableNtpShortcuts = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    prefs="${heliumPrefs}"
    mkdir -p "$(dirname "$prefs")"
    if [ -f "$prefs" ]; then
      tmp="$(mktemp)"
      ${pkgs.jq}/bin/jq -c '
        .ntp.shortcust_visible = false
        | .ntp.personal_shortcuts_visible = false
        | .ntp.custom_links_visible = false
      ' "$prefs" > "$tmp" && mv "$tmp" "$prefs"
    else
      printf '{"ntp":{"shortcust_visible":false,"personal_shortcuts_visible":false,"custom_links_visible":false}}\n' > "$prefs"
    fi
  '';
}
