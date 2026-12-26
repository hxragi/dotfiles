{
  appimageTools,
  callPackage,
  lib,
}:
let
  nvSources = callPackage ../_sources/generated.nix { };
  source = nvSources.elaris;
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
    description = "Web browser pairing Ladybird with a Rust native UI";
    homepage = "https://github.com/obliqueco/elaris";
    license = lib.licenses.bsd2;
    platforms = [ "x86_64-linux" ];
    mainProgram = "elaris";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
