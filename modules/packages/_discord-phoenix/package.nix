{
  lib,
  stdenv,
  buildFHSEnv,
  fetchurl,
  fetchFromGitHub,
  nodejs_24,
  brotli,
  makeWrapper,
  makeDesktopItem,
  copyDesktopItems,
  addDriverRunpath,
  alsa-lib,
  at-spi2-atk,
  at-spi2-core,
  atk,
  cairo,
  cups,
  dbus,
  expat,
  fontconfig,
  freetype,
  gdk-pixbuf,
  glib,
  gtk3,
  libdrm,
  libgbm,
  libglvnd,
  libnotify,
  libpulseaudio,
  libuuid,
  libva,
  libx11,
  libxcb,
  libxcomposite,
  libxcursor,
  libxdamage,
  libxext,
  libxfixes,
  libxi,
  libxkbcommon,
  libxrandr,
  libxrender,
  libxscrnsaver,
  libxshmfence,
  libxtst,
  nspr,
  nss,
  pango,
  pciutils,
  pipewire,
  speechd-minimal,
  systemdLibs,
  vulkan-loader,
  wayland,
}:

let
  sources = lib.importJSON ./sources.json;
  inherit (sources) version;

  patcher = fetchFromGitHub {
    owner = "Vendicated";
    repo = "DiscordPhoenixPatcher";
    inherit (sources.patcher) rev hash;
  };

  desktopItem = makeDesktopItem {
    name = "discord-phoenix";
    desktopName = "Discord Phoenix";
    genericName = "Internet Messenger";
    comment = "Discord's native client (unlocked development build)";
    exec = "discord-phoenix %U";
    icon = "discord-phoenix";
    startupWMClass = "com.discord.libdiscord";
    categories = [
      "Network"
      "InstantMessaging"
    ];
    mimeTypes = [ "x-scheme-handler/discord" ];
  };

  unwrapped = stdenv.mkDerivation {
    pname = "discord-phoenix-unwrapped";
    inherit version;

    src = fetchurl {
      inherit (sources) url hash;
      name = "discord-phoenix-${version}-linux-x64.distro";
    };

    nativeBuildInputs = [
      nodejs_24
      brotli
      makeWrapper
      copyDesktopItems
    ];

    dontUnpack = true;
    dontConfigure = true;
    dontStrip = true;
    dontPatchELF = true;

    buildPhase = ''
      runHook preBuild

      HOME=$TMPDIR node ${patcher}/scripts/patchDesktop.ts \
        --input $src \
        --sha256 ${sources.hash} \
        --platform linux \
        --architecture x64 \
        --output app

      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall

      mkdir -p $out/opt/discord-phoenix $out/bin

      cp -r app/. $out/opt/discord-phoenix/

      for icon in ${./icons}/*.png; do
        size=$(basename "$icon" .png)
        install -Dm644 "$icon" "$out/share/icons/hicolor/$size/apps/discord-phoenix.png"
      done

      makeWrapper $out/opt/discord-phoenix/DiscordDevelopment $out/bin/discord-phoenix \
        --prefix LD_LIBRARY_PATH : "$out/opt/discord-phoenix/lib/discord-phoenix:${addDriverRunpath.driverLink}/lib" \
        --suffix VK_ADD_DRIVER_FILES : "${addDriverRunpath.driverLink}/share/vulkan/icd.d" \
        --prefix XDG_DATA_DIRS : "${gtk3}/share/gsettings-schemas/${gtk3.name}/"

      runHook postInstall
    '';

    desktopItems = [ desktopItem ];

    meta = {
      description = "Discord Phoenix, Discord's new Rust client, patched to unblock early access";
      homepage = "https://github.com/Vendicated/DiscordPhoenixPatcher";
      downloadPage = "https://discord.com/download";
      license = lib.licenses.unfree;
      sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
      platforms = [ "x86_64-linux" ];
      mainProgram = "discord-phoenix";
    };
  };
in
buildFHSEnv {
  pname = "discord-phoenix";
  inherit version;

  targetPkgs = _pkgs: [
    stdenv.cc.cc.lib
    alsa-lib
    at-spi2-atk
    at-spi2-core
    atk
    cairo
    cups
    dbus
    expat
    fontconfig
    freetype
    gdk-pixbuf
    glib
    gtk3
    libdrm
    libgbm
    libglvnd
    libnotify
    libpulseaudio
    libuuid
    libva
    libx11
    libxcb
    libxcomposite
    libxcursor
    libxdamage
    libxext
    libxfixes
    libxi
    libxkbcommon
    libxrandr
    libxrender
    libxscrnsaver
    libxshmfence
    libxtst
    nspr
    nss
    pango
    pciutils
    pipewire
    speechd-minimal
    systemdLibs
    vulkan-loader
    wayland
  ];

  runScript = "${unwrapped}/bin/discord-phoenix";

  extraInstallCommands = ''
    ln -s ${unwrapped}/share $out/share
  '';

  inherit (unwrapped) meta;

  passthru = { inherit unwrapped; };
}
