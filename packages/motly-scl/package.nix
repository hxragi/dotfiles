{
  appimageTools,
  callPackage,
  lib,
}:
let
  nvSources = callPackage ../_sources/generated.nix { };
  source = nvSources.motly-scl;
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
    description = "Lightweight native desktop SoundCloud client built in Rust";
    homepage = "https://github.com/motly-suana/MotlySCL";
    license = lib.licenses.gpl3Only;
    platforms = [ "x86_64-linux" ];
    mainProgram = "motly-scl";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
