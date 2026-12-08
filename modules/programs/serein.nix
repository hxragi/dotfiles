{ inputs, ... }: {
  flake-file.inputs.serein.url = "github:ViceVerse-cz/Serein";

  flake.modules.homeManager.serein = { pkgs, ... }: {
    home.packages = [ inputs.serein.packages.${pkgs.stdenv.hostPlatform.system}.serein ];
  };
}
