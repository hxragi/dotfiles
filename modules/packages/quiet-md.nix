_: {
  perSystem =
    { pkgs, ... }:
    let
      sources = pkgs.callPackage ./_sources/generated.nix { };
      source = sources.quiet-md;
      inherit (source) pname version src;
      appimageContents = pkgs.appimageTools.extractType2 { inherit pname version src; };
      quietCli = pkgs.buildFHSEnv {
        name = "quiet";
        targetPkgs = pkgs.appimageTools.defaultFhsEnvArgs.targetPkgs;
        runScript = "${appimageContents}/usr/bin/quiet";
      };
    in
    {
      packages.quiet-md = pkgs.appimageTools.wrapType2 {
        inherit pname version src;

        extraInstallCommands = ''
          ln -s ${quietCli}/bin/quiet $out/bin/quiet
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
