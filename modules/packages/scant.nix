_: {
  perSystem =
    { pkgs, ... }:
    let
      sources = pkgs.callPackage ./_sources/generated.nix { };
      source = sources.scant;
    in
    {
      packages.scant = pkgs.stdenv.mkDerivation (_finalAttrs: {
        inherit (source) pname version src;

        nativeBuildInputs = [ pkgs.autoPatchelfHook ];

        buildInputs = [ pkgs.stdenv.cc.cc.lib ];

        sourceRoot = ".";

        installPhase = ''
          runHook preInstall

          install -Dm755 scant "$out/bin/scant"

          runHook postInstall
        '';

        meta = {
          description = "Minimal Rust agent harness with sandbox and meta context engine";
          homepage = "https://github.com/GavinScience01/scant";
          license = pkgs.lib.licenses.mit;
          platforms = [ "x86_64-linux" ];
          mainProgram = "scant";
        };
      });
    };
}
