{ inputs, pkgs, ... }:
let
  prismPkgs = (pkgs.extend inputs.prismnix.overlays.default).prismnix;
in
{
  imports = [
    ./options.nix
    ./configs
  ];

  programs.prismnix.instances."Setsuna" = {
    instance.config = {
      instanceType = {
        target = "InstanceType";
        value = "OneSix";
      };
      configVersion = {
        target = "ConfigVersion";
        value = "1.3";
      };
    };

    minecraft = {
      enable = true;
      version = "26.3";
      mod-loader = {
        enable = true;
        loader = "fabric";
      };
      mods = {
        fabric-api.enable = true;
      };
      packages = with prismPkgs; [
        # mods
        sodium
        (ferrite-core.override { version = "fabric-26.2"; })
        lithium
        modmenu
        visual-ratio
        entityculling
        immediatelyfast
        moreculling
        badoptimizations
        c2me-fabric
        krypton
        dynamic-fps
        sodium-extra
        reeses-sodium-options
        fzzy-config
        fabric-language-kotlin
        cloth-config
        appleskin
        mouse-tweaks
        malilib
        tweakeroo
        no-chat-reports
        rrls
        fast-ip-ping
        spark
        ixeris
        effecttimerplus
        continuity
        sound-physics-remastered
        creativecore
        ambientsounds
        presence-footsteps

        # resourcepacks
        (low-fire-pack.override { version = "pkg-1.3.0"; })

        # shaders
      ];
    };
  };
}
