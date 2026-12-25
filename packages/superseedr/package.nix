{
  autoPatchelfHook,
  callPackage,
  lib,
  stdenv,
}:
let
  nvSources = callPackage ../_sources/generated.nix { };
  source = nvSources.superseedr;
in
stdenv.mkDerivation (finalAttrs: {
  inherit (source) pname version src;

  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [ stdenv.cc.cc.lib ];

  installPhase = ''
    runHook preInstall

    install -Dm755 superseedr "$out/bin/superseedr"
    install -Dm644 LICENSE "$out/share/licenses/${finalAttrs.pname}/LICENSE"
    install -Dm644 README.md "$out/share/doc/${finalAttrs.pname}/README.md"
    install -Dm644 CHANGELOG.md "$out/share/doc/${finalAttrs.pname}/CHANGELOG.md"

    runHook postInstall
  '';

  meta = {
    description = "Terminal-based BitTorrent client written in Rust";
    homepage = "https://github.com/Jagalite/superseedr";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
    mainProgram = "superseedr";
  };
})
