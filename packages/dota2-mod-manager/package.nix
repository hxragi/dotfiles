{
  appimageTools,
  callPackage,
  lib,
}:
let
  nvSources = callPackage ../_sources/generated.nix { };
  source = nvSources.dota2-mod-manager;
  appimageContents = appimageTools.extract { inherit (source) pname version src; };
in
appimageTools.wrapType2 {
  inherit (source) pname version src;

  extraInstallCommands = ''
    desktop_file="$(find ${appimageContents} -maxdepth 2 -name '*.desktop' | head -n 1)"
    if [ -n "$desktop_file" ]; then
      install -m 444 -D "$desktop_file" "$out/share/applications/${source.pname}.desktop"
      sed -i "s|^Exec=.*|Exec=${source.pname}|" "$out/share/applications/${source.pname}.desktop"
    fi
    if [ -d "${appimageContents}/usr/share/icons" ]; then
      cp -r "${appimageContents}/usr/share/icons" "$out/share/"
    fi
  '';

  meta = {
    description = "Mod manager and modding toolkit for Dota 2";
    homepage = "https://github.com/dota2modmanager/dota2-mod-manager";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
    mainProgram = "dota2-mod-manager";
  };
}
