{
  perSystem =
    { pkgs, ... }:
    let
      sources = import ../packages/_sources/generated.nix { inherit (pkgs) fetchurl fetchzip; };
      source = sources.proton-cachyos;
    in
    {
      packages.proton-cachyos = pkgs.stdenvNoCC.mkDerivation (finalAttrs: {
        inherit (source) pname src;
        version = "${source.version}-x86_64_v3";

        outputs = [
          "out"
          "steamcompattool"
        ];

        buildCommand = ''
          runHook preBuild
          echo "${finalAttrs.pname} нельзя ставить в окружение, используй programs.steam.extraCompatPackages" > $out
          ln -s $src $steamcompattool
          runHook postBuild
        '';

        meta = {
          description = "Proton-CachyOS compatibility tool for Steam Play";
          homepage = "https://github.com/CachyOS/proton-cachyos";
          platforms = [ "x86_64-linux" ];
          sourceProvenance = [ pkgs.lib.sourceTypes.binaryNativeCode ];
        };
      });
    };
}
