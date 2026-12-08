{ inputs, ... }: {
  perSystem =
    { pkgs, ... }:
    let
      sources = import ./_sources/generated.nix { inherit (pkgs) fetchurl fetchzip; };
      source = sources.superseedr;
    in
    {
      packages.superseedr = pkgs.stdenv.mkDerivation (finalAttrs: {
        inherit (source) pname version src;

        nativeBuildInputs = [ pkgs.autoPatchelfHook ];

        buildInputs = [ pkgs.stdenv.cc.cc.lib ];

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
          license = pkgs.lib.licenses.mit;
          platforms = [ "x86_64-linux" ];
          mainProgram = "superseedr";
        };
      });
    };

  flake.modules.homeManager.superseedr = { pkgs, ... }: {
    home.packages = [ inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.superseedr ];
  };
}
