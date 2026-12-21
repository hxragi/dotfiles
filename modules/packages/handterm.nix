_: {
  perSystem =
    { pkgs, lib, ... }:
    let
      runtimeLibs = [
        pkgs.fontconfig
        pkgs.freetype
        pkgs.libxkbcommon
        pkgs.vulkan-loader
        pkgs.wayland
      ];
    in
    {
      packages.handterm = pkgs.rustPlatform.buildRustPackage {
        pname = "handterm";
        version = "0.1.0-unstable-2026-10-07";

        src = pkgs.fetchFromGitHub {
          owner = "1jehuang";
          repo = "handterm";
          rev = "acbe9627d73002828c63d85823854c5afaf68709";
          sha256 = "16nchzyhllkpjq5f6vh2g11rj7574233ajyngq96xk12c1zdv2g2";
        };

        cargoHash = "sha256-P2JiREJC9g5Z4DCJuP6Iaapu6T23iqeBKBGOXoPcFR0=";

        nativeBuildInputs = [
          pkgs.makeWrapper
          pkgs.pkg-config
        ];

        buildInputs = runtimeLibs;

        doCheck = false;

        postFixup = ''
          wrapProgram "$out/bin/handterm" \
            --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath runtimeLibs}"
        '';

        meta = {
          description = "Cross-platform terminal emulator (Wayland and macOS/Metal) focused on low latency and resource efficiency";
          homepage = "https://github.com/1jehuang/handterm";
          license = lib.licenses.mit;
          platforms = lib.platforms.linux;
          mainProgram = "handterm";
        };
      };
    };
}
