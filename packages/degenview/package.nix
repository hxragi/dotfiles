{
  autoPatchelfHook,
  callPackage,
  lib,
  libGL,
  libX11,
  libXcursor,
  libXi,
  libXrandr,
  libxkbcommon,
  makeDesktopItem,
  makeWrapper,
  stdenv,
  vulkan-loader,
  wayland,
}:
let
  nvSources = callPackage ../_sources/generated.nix { };
  source = nvSources.degenview;
  desktopItem = makeDesktopItem {
    name = "degenview";
    desktopName = "DegenView";
    comment = "Open-source alternative to TradingView with local Pine Script v6 execution";
    exec = "degenview";
    icon = "degenview";
    categories = [ "Finance" ];
  };
  runtimeLibs = [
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
stdenv.mkDerivation (_finalAttrs: {
  inherit (source) pname version src;

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];
  buildInputs = [ stdenv.cc.cc.lib ];

  sourceRoot = ".";

  installPhase = ''
    runHook preInstall

    install -Dm755 degenview "$out/bin/degenview"
    install -Dm644 degenview.png "$out/share/icons/hicolor/512x512/apps/degenview.png"
    install -Dm644 ${desktopItem}/share/applications/degenview.desktop "$out/share/applications/degenview.desktop"

    wrapProgram "$out/bin/degenview" \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath runtimeLibs}"

    runHook postInstall
  '';

  meta = {
    description = "Open-source alternative to TradingView with local Pine Script v6 execution";
    homepage = "https://github.com/degenview/degenview";
    license = lib.licenses.gpl3Only;
    platforms = [ "x86_64-linux" ];
    mainProgram = "degenview";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
