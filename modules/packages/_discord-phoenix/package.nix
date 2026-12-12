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
  gst_all_1,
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

  # Sunbird's injected loader. It is classified as a development build (the
  # launcher's version stamp is not next to it), so it never tries to update
  # itself and stays pinned by Nix.
  sunbird = stdenv.mkDerivation {
    pname = "sunbird-loader";
    inherit (sources.sunbird) version;

    src = fetchurl {
      inherit (sources.sunbird) url hash;
      name = "libphoenix-linux-x86_64.so";
    };

    dontUnpack = true;
    dontStrip = true;
    dontPatchELF = true;

    installPhase = ''
      install -Dm755 $src $out/lib/libphoenix.so
    '';

    meta = {
      description = "Sunbird loader for Discord Phoenix";
      homepage = "https://github.com/sunbird-tools/sunbird";
      license = lib.licenses.eupl12;
      platforms = [ "x86_64-linux" ];
      sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    };
  };

  # Only the Nitro plugin is installed; the rest of Sunbird's catalog stays
  # available through its own settings, but nothing else is preinstalled.
  fakenitro = fetchurl {
    inherit (sources.fakenitro) url hash;
    name = "fakenitro.wasm";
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

      # Sunbird hooks the settings render by signature, so only open the access
      # gate here and leave the Experiments panel patch out of the binary.
      HOME=$TMPDIR node ${patcher}/scripts/patchDesktop.ts \
        --input $src \
        --sha256 ${sources.hash} \
        --platform linux \
        --architecture x64 \
        --no-experiments \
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
        --set LD_PRELOAD "${sunbird}/lib/libphoenix.so" \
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
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-plugins-ugly
    gst_all_1.gst-libav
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

  passthru = { inherit unwrapped sunbird fakenitro; };
}
