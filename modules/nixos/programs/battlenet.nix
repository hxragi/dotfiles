{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.programs.battlenet;
  protonCachyos = pkgs.callPackage ../../../packages/proton-cachyos.nix { };

  battlenet = pkgs.writeShellScriptBin "battlenet" ''
    set -euo pipefail

    export WINEPREFIX="''${XDG_DATA_HOME:-$HOME/.local/share}/battlenet"
    export GAMEID="umu-battlenet"
    export STORE="battlenet"
    export PROTONPATH="${protonCachyos.steamcompattool}"
    export WINE_SIMULATE_WRITECOPY="1"

    bnet_exe="$WINEPREFIX/drive_c/Program Files (x86)/Battle.net/Battle.net.exe"
    bnet_launcher="$WINEPREFIX/drive_c/Program Files (x86)/Battle.net/Battle.net Launcher.exe"
    setup_url="https://www.battle.net/download/getInstallerForGame?os=win&version=LIVE&gameProgram=BATTLENET_APP"

    if [ ! -e "$bnet_exe" ] && [ ! -e "$bnet_launcher" ]; then
      echo "Battle.net not found in $WINEPREFIX, downloading installer..."
      cache_dir="''${XDG_CACHE_HOME:-$HOME/.cache}/battlenet"
      ${pkgs.coreutils}/bin/mkdir -p "$cache_dir" "$WINEPREFIX"
      setup="$cache_dir/Battle.net-Setup.exe"
      ${pkgs.curl}/bin/curl -fL "$setup_url" -o "$setup"
      echo "Launching Battle.net installer. Complete setup, then close the installer/login window."
      ${pkgs.umu-launcher}/bin/umu-run "$setup" "$@"
      exit 0
    fi

    if [ -e "$bnet_launcher" ]; then
      exec ${pkgs.umu-launcher}/bin/umu-run "$bnet_launcher" "$@"
    fi

    exec ${pkgs.umu-launcher}/bin/umu-run "$bnet_exe" "$@"
  '';

  desktopItem = pkgs.makeDesktopItem {
    name = "battlenet";
    desktopName = "Battle.net";
    comment = "Blizzard Battle.net launcher (Proton-CachyOS via umu-launcher)";
    exec = "${battlenet}/bin/battlenet";
    terminal = false;
    type = "Application";
    categories = [ "Game" ];
  };
in
{
  options.my.programs.battlenet.enable = lib.mkEnableOption "Battle.net (umu-launcher + Proton-CachyOS wrapper)";

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [
      battlenet
      desktopItem
      pkgs.umu-launcher
      pkgs.winetricks
    ];
  };
}
