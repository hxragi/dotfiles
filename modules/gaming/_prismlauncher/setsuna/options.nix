{ lib, ... }:
let
  toOptionsTxt =
    attrs:
    lib.concatStringsSep "\n" (
      lib.mapAttrsToList (
        k: v:
        let
          val =
            if builtins.isBool v then
              lib.boolToString v
            else if builtins.isList v then
              builtins.toJSON v
            else
              toString v;
        in
        "${k}:${val}"
      ) attrs
    );

  video = {
    version = 5023;
    ao = true;
    biomeBlendRadius = 2;
    chunkSectionFadeInTime = 0.75;
    cutoutLeaves = true;
    enableVsync = false;
    entityDistanceScaling = 1.0;
    entityShadows = true;
    forceUnicodeFont = false;
    japaneseGlyphVariants = false;
    fov = 0.875;
    fovEffectScale = 0.0;
    darknessEffectScale = 0.0;
    glintSpeed = 0.0;
    glintStrength = 0.0;
    preferredGraphicsBackend = ''"vulkan"'';
    graphicsPreset = ''"custom"'';
    prioritizeChunkUpdates = 1;
    fullscreen = true;
    exclusiveFullscreen = false;
    macFullscreenMenuVisibility = false;
    gamma = 1.0;
    guiScale = 2;
    debugGuiScale = 0;
    maxAnisotropyBit = 1;
    textureFiltering = 1;
    maxFps = 140;
    improvedTransparency = false;
    inactivityFpsLimit = ''"afk"'';
    mipmapLevels = 4;
    particles = 2;
    reducedDebugInfo = false;
    renderClouds = ''"fast"'';
    cloudRange = 64;
    renderDistance = 12;
    simulationDistance = 12;
    screenEffectScale = 0.0;
    vignette = false;
    weatherRadius = 10;
    menuBackgroundBlurriness = 5;
    panoramaScrollSpeed = 1.0;
  };

  gameplay = {
    lang = "en_us";
    lastServer = "";
    resourcePacks = [
      "vanilla"
      "file/noctarine-resourcepack.zip"
    ];
    incompatibleResourcePacks = [ ];
    autoJump = false;
    rotateWithMinecart = false;
    operatorItemsTab = false;
    autoSuggestions = true;
    bobView = false;
    toggleCrouch = false;
    toggleSprint = true;
    toggleAttack = false;
    toggleUse = false;
    sprintWindow = 7;
    damageTiltStrength = 0.0;
    mainHand = ''"right"'';
    attackIndicator = 1;
    tutorialStep = "movement";
    pauseOnLostFocus = true;
    overrideWidth = 0;
    overrideHeight = 0;
    useNativeTransport = true;
    allowCursorChanges = true;
    quitShortcuts = true;
    ctrlClickEmulatesRightClick = false;
    glDebugVerbosity = 1;
    skipMultiplayerWarning = true;
    hideMatchedNames = true;
    joinedFirstServer = false;
    syncChunkWrites = false;
    showAutosaveIndicator = true;
    allowServerListing = true;
    inGameNotification = false;
    sharePresence = ''"all"'';
    onlyShowSecureChat = false;
    saveChatDrafts = false;
    telemetryOptInExtra = false;
    onboardAccessibility = false;
    startedCleanly = true;
    realmsNotifications = true;
    showSubtitles = false;
    directionalAudio = false;
    darkMojangStudiosBackground = false;
    hideLightningFlashes = false;
    hideSplashTexts = false;
    highContrast = false;
    highContrastBlockOutline = false;
    narrator = 0;
    narratorHotkey = true;
    advancedItemTooltips = false;
    hideServerAddress = false;
    discrete_mouse_scroll = false;
    invertXMouse = false;
    invertYMouse = false;
    mouseSensitivity = 0.30633802816901406;
    mouseWheelSensitivity = 1.0;
  };

  chat = {
    chatVisibility = 0;
    chatOpacity = 1.0;
    chatLineSpacing = 0.0;
    textBackgroundOpacity = 0.5;
    backgroundForChatOnly = true;
    chatColors = true;
    chatLinks = true;
    chatLinksPrompt = true;
    chatHeightFocused = 1.0;
    chatDelay = 0.0;
    chatHeightUnfocused = 0.4375;
    chatScale = 1.0;
    chatWidth = 1.0;
    notificationDisplayTime = 1.0;
  };

  sound = {
    soundDevice = ''""'';
    musicToast = ''"never"'';
    musicFrequency = ''"DEFAULT"'';
    soundCategory_master = 0.15397350993377484;
    soundCategory_music = 0.11795774647887323;
    soundCategory_record = 0.06338028169014084;
    soundCategory_weather = 0.0;
    soundCategory_block = 0.14788732394366197;
    soundCategory_hostile = 0.3274647887323944;
    soundCategory_neutral = 0.13380281690140844;
    soundCategory_player = 0.18661971830985916;
    soundCategory_ambient = 0.18309859154929578;
    soundCategory_voice = 0.2992957746478873;
    soundCategory_ui = 0.13732394366197184;
  };

  skin = {
    modelPart_cape = true;
    modelPart_jacket = true;
    modelPart_left_sleeve = true;
    modelPart_right_sleeve = true;
    modelPart_left_pants_leg = true;
    modelPart_right_pants_leg = true;
    modelPart_hat = true;
  };

  controls = {
    "key_key.attack" = "key.mouse.left";
    "key_key.use" = "key.mouse.right";
    "key_key.forward" = "key.keyboard.w";
    "key_key.left" = "key.keyboard.a";
    "key_key.back" = "key.keyboard.s";
    "key_key.right" = "key.keyboard.d";
    "key_key.jump" = "key.keyboard.space";
    "key_key.sneak" = "key.keyboard.left.shift";
    "key_key.sprint" = "key.keyboard.left.control";
    "key_key.drop" = "key.keyboard.g";
    "key_key.inventory" = "key.keyboard.e";
    "key_key.chat" = "key.keyboard.t";
    "key_key.playerlist" = "key.keyboard.tab";
    "key_key.pickItem" = "key.mouse.middle";
    "key_key.command" = "key.keyboard.slash";
    "key_key.friends" = "key.keyboard.o";
    "key_key.socialInteractions" = "key.keyboard.p";
    "key_key.toggleGui" = "key.keyboard.f1";
    "key_key.toggleSpectatorShaderEffects" = "key.keyboard.f4";
    "key_key.screenshot" = "key.keyboard.f2";
    "key_key.togglePerspective" = "key.keyboard.f5";
    "key_key.smoothCamera" = "key.keyboard.unknown";
    "key_key.fullscreen" = "key.keyboard.f11";
    "key_key.spectatorOutlines" = "key.keyboard.unknown";
    "key_key.spectatorHotbar" = "key.mouse.middle";
    "key_key.swapOffhand" = "key.keyboard.q";
    "key_key.saveToolbarActivator" = "key.keyboard.unknown";
    "key_key.loadToolbarActivator" = "key.keyboard.unknown";
    "key_key.advancements" = "key.keyboard.l";
    "key_key.quickActions" = "key.keyboard.g";
    "key_key.debug.overlay" = "key.keyboard.f3";
    "key_key.debug.modifier" = "key.keyboard.f3";
    "key_key.hotbar.1" = "key.keyboard.1";
    "key_key.hotbar.2" = "key.keyboard.2";
    "key_key.hotbar.3" = "key.keyboard.3";
    "key_key.hotbar.4" = "key.keyboard.4";
    "key_key.hotbar.5" = "key.keyboard.f";
    "key_key.hotbar.6" = "key.keyboard.x";
    "key_key.hotbar.7" = "key.mouse.4";
    "key_key.hotbar.8" = "key.mouse.5";
    "key_key.hotbar.9" = "key.keyboard.r";
    "key_key.debug.reloadChunk" = "key.keyboard.a";
    "key_key.debug.showHitboxes" = "key.keyboard.b";
    "key_key.debug.clearChat" = "key.keyboard.d";
    "key_key.debug.crash" = "key.keyboard.c";
    "key_key.debug.showChunkBorders" = "key.keyboard.g";
    "key_key.debug.showAdvancedTooltips" = "key.keyboard.h";
    "key_key.debug.copyRecreateCommand" = "key.keyboard.i";
    "key_key.debug.spectate" = "key.keyboard.n";
    "key_key.debug.switchGameMode" = "key.keyboard.f4";
    "key_key.debug.debugOptions" = "key.keyboard.f6";
    "key_key.debug.focusPause" = "key.keyboard.p";
    "key_key.debug.dumpDynamicTextures" = "key.keyboard.s";
    "key_key.debug.reloadResourcePacks" = "key.keyboard.t";
    "key_key.debug.profiling" = "key.keyboard.l";
    "key_key.debug.copyLocation" = "key.keyboard.c";
    "key_key.debug.dumpVersion" = "key.keyboard.v";
    "key_key.debug.profilingChart" = "key.keyboard.1";
    "key_key.debug.fpsCharts" = "key.keyboard.2";
    "key_key.debug.networkCharts" = "key.keyboard.3";
    "key_key.debug.lightmapTexture" = "key.keyboard.4";
    "key_key.debug.improvedTransparency" = "key.keyboard.unknown";
    "key_key.dynamic_fps.toggle_forced" = "key.keyboard.unknown";
    "key_key.dynamic_fps.toggle_disabled" = "key.keyboard.unknown";
    "key_key.entityculling.toggle" = "key.keyboard.unknown";
    "key_key.entityculling.toggleBoxes" = "key.keyboard.unknown";
    "key_key.modmenu.open_menu" = "key.keyboard.unknown";
    "key_key.visual-ratio.increaseKey" = "key.keyboard.unknown";
    "key_key.visual-ratio.decreaseKey" = "key.keyboard.unknown";
  };
in
{
  programs.prismnix.instances."Setsuna".file."options.txt" = {
    copy = true;
    text = toOptionsTxt (video // gameplay // chat // sound // skin // controls);
  };
}
