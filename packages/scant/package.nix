{
  autoPatchelfHook,
  callPackage,
  lib,
  stdenv,
}:
let
  nvSources = callPackage ../_sources/generated.nix { };
  source = nvSources.scant;
in
stdenv.mkDerivation (_finalAttrs: {
  inherit (source) pname version src;

  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [ stdenv.cc.cc.lib ];

  sourceRoot = ".";

  installPhase = ''
    runHook preInstall

    install -Dm755 scant "$out/bin/scant"

    runHook postInstall
  '';

  meta = {
    description = "Minimal Rust agent harness with sandbox and meta context engine";
    homepage = "https://github.com/GavinScience01/scant";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
    mainProgram = "scant";
  };
})
