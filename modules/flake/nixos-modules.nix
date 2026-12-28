{ inputs, ... }:
{
  flake.nixosModules = {
    hjem-base = {
      imports = [
        inputs.hjem.nixosModules.default
        ../../modules/nixos/hjem.nix
      ];
    };

    secrets = {
      imports = [
        inputs.agenix.nixosModules.default
        ../../modules/nixos/secrets.nix
      ];
    };

    persistence = {
      imports = [
        inputs.impermanence.nixosModules.impermanence
        ../../modules/nixos/persistence.nix
        ../../modules/nixos/boot/impermanence-rollback.nix
      ];
    };

    disko = {
      imports = [
        inputs.disko.nixosModules.disko
      ];
    };

    boot-loader = {
      imports = [
        ../../modules/nixos/boot/loader.nix
      ];
    };

    boot-secureboot = {
      imports = [
        inputs.lanzaboote.nixosModules.default
        ../../modules/nixos/boot/secureboot.nix
      ];
    };

    boot-initrd = {
      imports = [
        ../../modules/nixos/boot/initrd.nix
      ];
    };

    memory = {
      imports = [
        ../../modules/nixos/core/memory.nix
      ];
    };

    privilege = {
      imports = [
        ../../modules/nixos/core/privilege.nix
      ];
    };

    networking = {
      imports = [
        ../../modules/nixos/core/networking.nix
      ];
    };

    dns = {
      imports = [
        ../../modules/nixos/network/dns.nix
      ];
    };

    audio = {
      imports = [
        ../../modules/nixos/core/audio.nix
      ];
    };

    power = {
      imports = [
        ../../modules/nixos/core/power.nix
      ];
    };

    hardening = {
      imports = [
        ../../modules/nixos/core/hardening.nix
      ];
    };

    sandboxing = {
      imports = [
        ../../modules/nixos/core/sandboxing.nix
      ];
    };

    umbriel = {
      imports = [
        ../../modules/nixos/desktop/umbriel.nix
      ];
    };

    noctalia = {
      imports = [
        ../../modules/nixos/desktop/noctalia.nix
        { _module.args.noctaliaPlugins = inputs.noctalia-plugins; }
      ];
    };

    greeter = {
      imports = [
        ../../modules/nixos/desktop/greeter.nix
      ];
    };

    ghostty = {
      imports = [
        ../../modules/nixos/desktop/ghostty.nix
      ];
    };

    kmscon = {
      imports = [
        ../../modules/nixos/desktop/kmscon.nix
      ];
    };

    shell = {
      imports = [
        ../../modules/nixos/desktop/shell.nix
      ];
    };

    cli = {
      imports = [
        ../../modules/nixos/desktop/cli.nix
      ];
    };

    nixvim = {
      imports = [
        inputs.nixvim.nixosModules.nixvim
        ../../modules/nixos/desktop/nixvim
      ];
    };

    vcs = {
      imports = [
        ../../modules/nixos/desktop/vcs.nix
      ];
    };

    tools = {
      imports = [
        ../../modules/nixos/desktop/tools.nix
      ];
    };

    gui = {
      imports = [
        ../../modules/nixos/desktop/gui.nix
      ];
    };

    helium = {
      imports = [
        ../../modules/nixos/desktop/helium.nix
        { _module.args.helium = inputs.helium; }
      ];
    };

    antigravity = {
      imports = [
        ../../modules/nixos/desktop/antigravity.nix
      ];
    };

    stylix = {
      imports = [
        inputs.stylix.nixosModules.stylix
        ../../modules/theme/stylix.nix
      ];
    };

    fontconfig = {
      imports = [
        ../../modules/theme/fontconfig.nix
      ];
    };
  };
}
