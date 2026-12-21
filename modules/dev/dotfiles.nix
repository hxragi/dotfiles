{
  perSystem = { config, pkgs, ... }: {
    devShells = {
      default = config.devShells.dotfiles;

      dotfiles = pkgs.mkShell {
        packages = builtins.attrValues {
          inherit (pkgs)
            just
            gitMinimal
            sops
            nixd
            nixfmt
            nvfetcher
            lua-language-server
            stylua
            yaml-language-server
            yamlfmt
            ;
        };

        NIX_CONFIG = "experimental-features = nix-command flakes";
      };
    };
  };
}
