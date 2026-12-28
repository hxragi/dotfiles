# Helium browser: package, managed policies/preferences, and persistence-friendly config.
{
  config,
  lib,
  pkgs,
  helium ? null,
  ...
}:
let
  p = config.theme.palette;
  user = "hxragi";

  heliumPackage =
    if helium != null then
      helium.packages.${pkgs.stdenv.hostPlatform.system}.default
    else
      pkgs.helium;

  policies = {
    BrowserSignin = 0;
    BrowserThemeColor = p.base01;
    PasswordManagerEnabled = false;
    SyncDisabled = true;
    SpellcheckEnabled = false;
    BookmarkBarEnabled = false;
    DefaultDownloadDirectory = "\${user_home}/downloads";
    PromptForDownload = false;
    ExtensionInstallForcelist = [
      "acmacodkjbdgmoleebolmdjonilkdbch"
      "bcgdcfpmengdnbjjoedmcljanocagdeb"
      "ghmbeldphafepmbegfdlkpapadhbakde"
      "icmcnpnipgnhndnbegoloogheblokbem"
      "iledlaeogohbilgbfhmbgkgmpplbfboh"
      "gppongmhjkpfnbhagpmjfkannfbllamg"
    ];
  };

  desiredPrefs = builtins.toJSON {
    ntp = {
      shortcuts_visible = false;
      personal_shortcuts_visible = false;
      custom_links_visible = false;
    };
    helium.browser = {
      dynamic_toolbar = true;
      compact_mode = true;
      frameless_mode = true;
      zen_mode = true;
    };
  };

  prefsScript = pkgs.writeShellScript "helium-configure-prefs" ''
    prefs="/home/${user}/.config/net.imput.helium/Default/Preferences"
    mkdir -p "$(dirname "$prefs")"
    desired='${desiredPrefs}'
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
in
{
  environment.systemPackages = [ heliumPackage ];

  environment.etc = {
    "chromium/policies/managed/helium-nixos.json".text = builtins.toJSON policies;
    "helium/policies/managed/helium-nixos.json".text = builtins.toJSON policies;
  };

  systemd.user.services.helium-prefs = {
    description = "Configure Helium browser preferences";
    wantedBy = [ "default.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = prefsScript;
    };
  };
}
