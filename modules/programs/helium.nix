{ config, inputs, ... }:
let
  inherit (config.meta) user;
in
{
  flake-file.inputs.helium = {
    url = "github:oxcl/nix-flake-helium-browser";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.modules = {
    nixos.helium =
      { config, lib, ... }:
      let
        policies = config.home-manager.users.${user}.programs.helium.policies or { };
      in
      {
        nixpkgs.overlays = [ inputs.helium.overlays.default ];

        environment.etc = lib.optionalAttrs (policies != { }) {
          "chromium/policies/managed/helium-nixos.json".text = builtins.toJSON policies;
          "helium/policies/managed/helium-nixos.json".text = builtins.toJSON policies;
        };
      };

    homeManager.helium =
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
        imports = [ inputs.helium.homeModules.default ];

        programs.helium = {
          enable = true;
          package = pkgs.helium;
          flags = [
            "--ozone-platform=wayland"
            "--disable-features=NtpSimplification,BookmarkBar,Translate,MediaRouter"
          ];

          policies = {
            "BrowserSignin" = 0;
            "PasswordManagerEnabled" = false;
            "SyncDisabled" = true;
            "SpellcheckEnabled" = false;
            "BookmarkBarEnabled" = false;
            "DefaultDownloadDirectory" = "\${user_home}/downloads";
            "PromptForDownload" = false;
            "ExtensionInstallForcelist" = [
              "acmacodkjbdgmoleebolmdjonilkdbch"
              "bcgdcfpmengdnbjjoedmcljanocagdeb"
              "ghmbeldphafepmbegfdlkpapadhbakde"
              "icmcnpnipgnhndnbegoloogheblokbem"
              "iledlaeogohbilgbfhmbgkgmpplbfboh"
              "gppongmhjkpfnbhagpmjfkannfbllamg"
            ];
          };
        };

        home.activation.heliumConfigurePreferences = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          prefs="${heliumPrefs}"
          mkdir -p "$(dirname "$prefs")"

          desired='{
            "ntp": {
              "shortcuts_visible": false,
              "personal_shortcuts_visible": false,
              "custom_links_visible": false
            },
            "helium": {
              "browser": {
                "dynamic_toolbar": true,
                "compact_mode": true,
                "frameless_mode": true,
                "zen_mode": true
              }
            }
          }'

          if [ -f "$prefs" ]; then
            if ${lib.getExe' pkgs.procps "pgrep"} -x helium >/dev/null 2>&1; then
              exit 0
            fi
            tmp="$(mktemp "$prefs.XXXXXX")"
            if ${lib.getExe pkgs.jq} -c --argjson desired "$desired" '. * $desired' "$prefs" > "$tmp"; then
              if ! ${lib.getExe' pkgs.diffutils "cmp"} -s "$tmp" "$prefs"; then
                chmod --reference="$prefs" "$tmp"
                mv "$tmp" "$prefs"
              else
                rm -f "$tmp"
              fi
            else
              rm -f "$tmp"
            fi
          else
            printf '%s\n' "$desired" > "$prefs"
          fi
        '';
      };
  };
}
