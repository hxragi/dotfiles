{ inputs, ... }: {
  perSystem = { pkgs, self', ... }: {
    packages.battlenet = pkgs.callPackage (
      {
        lib,
        symlinkJoin,
        writeShellScriptBin,
        makeDesktopItem,
        coreutils,
        curl,
        umu-launcher,
        proton-cachyos,
      }:
      let
        script = writeShellScriptBin "battlenet" ''
          set -euo pipefail

          export WINEPREFIX="''${XDG_DATA_HOME:-$HOME/.local/share}/battlenet"
          export GAMEID="umu-battlenet"
          export STORE="battlenet"
          export PROTONPATH="${proton-cachyos.steamcompattool}"
          export WINE_SIMULATE_WRITECOPY="1"
          export PROTON_USE_XALIA="0"
          export PROTON_ENABLE_WAYLAND="1"
          export PROTON_LOG="0"

          bnet_exe="$WINEPREFIX/drive_c/Program Files (x86)/Battle.net/Battle.net.exe"
          bnet_launcher="$WINEPREFIX/drive_c/Program Files (x86)/Battle.net/Battle.net Launcher.exe"
          setup_url="https://www.battle.net/download/getInstallerForGame?os=win&version=LIVE&gameProgram=BATTLENET_APP"

          if [ ! -e "$bnet_exe" ] && [ ! -e "$bnet_launcher" ]; then
            echo "Battle.net not found in $WINEPREFIX, downloading installer..."
            cache_dir="''${XDG_CACHE_HOME:-$HOME/.cache}/battlenet"
            ${lib.getExe' coreutils "mkdir"} -p "$cache_dir" "$WINEPREFIX"
            setup="$cache_dir/Battle.net-Setup.exe"
            ${lib.getExe curl} -fL "$setup_url" -o "$setup"
            echo "Launching Battle.net installer. Complete setup, then close the installer/login window."
            ${lib.getExe' umu-launcher "umu-run"} "$setup" "$@"
            exit 0
          fi

          if [ -e "$bnet_launcher" ]; then
            exec ${lib.getExe' umu-launcher "umu-run"} "$bnet_launcher" --in-process-gpu "$@"
          fi

          exec ${lib.getExe' umu-launcher "umu-run"} "$bnet_exe" --in-process-gpu "$@"
        '';

        desktopItem = makeDesktopItem {
          name = "battlenet";
          desktopName = "Battle.net";
          comment = "Blizzard Battle.net launcher (Proton-CachyOS via umu-launcher)";
          exec = lib.getExe script;
          terminal = false;
          type = "Application";
          categories = [ "Game" ];
        };
      in
      symlinkJoin {
        name = "battlenet";
        paths = [
          script
          desktopItem
        ];

        meta = {
          description = "Blizzard Battle.net launcher (Proton-CachyOS via umu-launcher)";
          mainProgram = "battlenet";
          platforms = lib.platforms.linux;
        };
      }
    ) { inherit (self'.packages) proton-cachyos; };
  };

  flake.modules.nixos.battlenet =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.my.programs.battlenet;
    in
    {
      options.my.programs.battlenet.enable = lib.mkEnableOption "Battle.net";

      config = lib.mkIf cfg.enable {
        environment.systemPackages = [
          inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.battlenet
          pkgs.umu-launcher
          pkgs.winetricks
        ];
      };
    };
}
