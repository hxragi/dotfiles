{ inputs, ... }: {
  perSystem =
    { pkgs, ... }:
    let
      sources = import ../packages/_sources/generated.nix { inherit (pkgs) fetchurl fetchzip; };
      source = sources.dota2-mod-manager;
      appimageContents = pkgs.appimageTools.extract { inherit (source) pname version src; };
    in
    {
      packages.dota2-mod-manager = pkgs.appimageTools.wrapType2 {
        inherit (source) pname version src;

        extraInstallCommands = ''
          desktop_file="$(find ${appimageContents} -maxdepth 2 -name '*.desktop' | head -n 1)"
          if [ -n "$desktop_file" ]; then
            install -m 444 -D "$desktop_file" "$out/share/applications/${source.pname}.desktop"
            substituteInPlace "$out/share/applications/${source.pname}.desktop" \
              --replace-fail 'Exec=dota-2-mod-manager' 'Exec=${source.pname}'
          fi
          if [ -d "${appimageContents}/usr/share/icons" ]; then
            cp -r "${appimageContents}/usr/share/icons" "$out/share/"
          fi
        '';

        meta = {
          description = "Mod manager and modding toolkit for Dota 2";
          homepage = "https://github.com/dota2modmanager/dota2-mod-manager";
          license = pkgs.lib.licenses.mit;
          platforms = [ "x86_64-linux" ];
          mainProgram = "dota2-mod-manager";
        };
      };
    };

  flake.modules.homeManager.dota2-mod-manager = { pkgs, ... }: {
    home.packages = [ inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.dota2-mod-manager ];
  };
}
