_: {
  perSystem =
    { pkgs, ... }:
    let
      sources = pkgs.callPackage ./_sources/generated.nix { };
      source = sources.degenview;
      desktopItem = pkgs.makeDesktopItem {
        name = "degenview";
        desktopName = "DegenView";
        comment = "Open-source alternative to TradingView with local Pine Script v6 execution";
        exec = "degenview";
        icon = "degenview";
        categories = [ "Finance" ];
      };
      runtimeLibs = with pkgs; [
        libGL
        libxkbcommon
        vulkan-loader
        wayland
        libX11
        libXcursor
        libXi
        libXrandr
      ];
    in
    {
      packages.degenview = pkgs.stdenv.mkDerivation {
        inherit (source) pname version src;

        nativeBuildInputs = [
          pkgs.autoPatchelfHook
          pkgs.makeWrapper
        ];

        buildInputs = [
          pkgs.stdenv.cc.cc.lib
        ];

        sourceRoot = ".";

        installPhase = ''
          runHook preInstall

          install -Dm755 degenview "$out/bin/degenview"
          install -Dm644 degenview.png "$out/share/icons/hicolor/512x512/apps/degenview.png"
          install -Dm644 ${desktopItem}/share/applications/degenview.desktop "$out/share/applications/degenview.desktop"

          wrapProgram "$out/bin/degenview" \
            --prefix LD_LIBRARY_PATH : "${pkgs.lib.makeLibraryPath runtimeLibs}"

          runHook postInstall
        '';

        meta = {
          description = "Open-source alternative to TradingView with local Pine Script v6 execution";
          homepage = "https://github.com/degenview/degenview";
          license = pkgs.lib.licenses.gpl3Only;
          platforms = [ "x86_64-linux" ];
          mainProgram = "degenview";
          sourceProvenance = with pkgs.lib.sourceTypes; [ binaryNativeCode ];
        };
      };
    };
}
