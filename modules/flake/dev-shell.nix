_: {
  perSystem =
    { pkgs, ... }:
    {
      devShells.default = pkgs.mkShellNoCC {
        packages = [
          pkgs.betterleaks
          pkgs.deadnix
          pkgs.ndg
          pkgs.nixfmt-tree
          pkgs.statix
          pkgs.tix
        ];
      };
    };
}
