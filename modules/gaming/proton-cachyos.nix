{
  perSystem =
    { pkgs, ... }:
    let
      sources = pkgs.callPackage ../packages/_sources/generated.nix { };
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
          mkdir -p $steamcompattool
          tar -xf $src --strip-components=1 -C $steamcompattool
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
