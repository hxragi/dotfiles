{ inputs }:
{ pkgs, ... }:
let
  prismPkgs = (pkgs.extend inputs.prismnix.overlays.default).prismnix;
  noctarineResourcepack = pkgs.runCommandLocal "noctarine-resourcepack" { } ''
    mkdir -p $out/minecraft/resourcepacks
    cp ${./noctarine-resourcepack.zip} $out/minecraft/resourcepacks/noctarine-resourcepack.zip
  '';
in
{
  imports = [
    ./options.nix
    ./configs
  ];

  programs.prismnix.instances."Setsuna" = {
    file."allowed_symlinks.txt".text = ''
      [prefix]/nix/store/
    '';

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
      packages =
        builtins.attrValues {
          inherit (prismPkgs)
            # mods
            sodium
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
            zoomify
            yacl
            ;
        }
        ++ [
          (prismPkgs.ferrite-core.override { version = "fabric-26.2"; })
          # resourcepacks
          (prismPkgs.low-fire-pack.override { version = "pkg-1.3.0"; })
          noctarineResourcepack
        ];
    };
  };
}
