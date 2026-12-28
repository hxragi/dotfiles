{
  lib,
  stdenvNoCC,
  fetchurl,
}:

stdenvNoCC.mkDerivation rec {
  pname = "m3e-cursors";
  version = "1.2.0";

  src = fetchurl {
    url = "https://github.com/XDanfr/M3E-Cursors/releases/download/v${version}/M3E-Purple.tar.gz";
    sha256 = "1e0a9e1533cba51e8cc1d543e89c548309c16fc96fad41b1340d9ad71c88900e";
  };

  sourceRoot = ".";
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/share/icons/M3E-Purple"
    if [ -d "M3E-Purple" ]; then
      cp -r M3E-Purple/* "$out/share/icons/M3E-Purple/"
    else
      cp -r * "$out/share/icons/M3E-Purple/"
    fi
    runHook postInstall
  '';

  meta = {
    description = "Material 3 Expressive cursor theme (Purple variant)";
    homepage = "https://github.com/XDanfr/M3E-Cursors";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
  };
}
