{ inputs, ... }: {
  perSystem =
    { system, ... }:
    let
      pkgs = import inputs.nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
    in
    {
      packages.discord-phoenix = pkgs.callPackage ./_discord-phoenix/package.nix { };
    };

  flake.modules.homeManager.discord-phoenix =
    { config, pkgs, ... }:
    let
      discordPhoenix = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.discord-phoenix;
    in
    {
      home = {
        packages = [ discordPhoenix ];

        file."${config.xdg.dataHome}/discord-phoenix/sunbird/plugins/fakenitro.wasm".source =
          discordPhoenix.passthru.fakenitro;
      };
    };
}
