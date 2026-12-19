_: {
  perSystem =
    { pkgs, ... }:
    let
      pname = "quiet-md";
      version = "0.2.13";
      src = pkgs.fetchurl {
        url = "https://github.com/s1dashu/quiet-md/releases/download/v${version}/quiet-md-${version}-x86_64.AppImage";
        hash = "sha256-TBJdTvaM1HfM75vXmdI7fc3qsQ888aHNiQFX+kZGHbY=";
      };
      appimageContents = pkgs.appimageTools.extractType2 { inherit pname version src; };
    in
    {
      packages.quiet-md = pkgs.appimageTools.wrapType2 {
        inherit pname version src;

        extraInstallCommands = ''
          if [ -f ${appimageContents}/com.s1dashu.quietmd.desktop ]; then
            install -Dm444 ${appimageContents}/com.s1dashu.quietmd.desktop -t $out/share/applications
            substituteInPlace $out/share/applications/com.s1dashu.quietmd.desktop \
              --replace-fail 'Exec=quiet_md' 'Exec=quiet-md'
          fi
          if [ -d ${appimageContents}/usr/share/icons ]; then
            cp -r ${appimageContents}/usr/share/icons $out/share/
          fi
        '';

        meta = {
          description = "Local-first notes app built in Rust and GPUI";
          homepage = "https://quiet.md";
          license = pkgs.lib.licenses.mit;
          platforms = [ "x86_64-linux" ];
          mainProgram = "quiet-md";
          sourceProvenance = with pkgs.lib.sourceTypes; [ binaryNativeCode ];
        };
      };
    };
}
