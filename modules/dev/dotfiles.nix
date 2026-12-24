{
  perSystem = { config, pkgs, ... }: {
    devShells = {
      default = config.devShells.dotfiles;

      dotfiles = pkgs.mkShellNoCC {
        packages = builtins.attrValues {
          inherit (pkgs)
            just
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
      };
    };
  };
}
