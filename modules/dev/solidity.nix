{
  perSystem = { pkgs, ... }: {
    devShells.solidity = pkgs.mkShell {
      packages = [
        pkgs.foundry
        pkgs.solc
        pkgs.slither-analyzer
      ];
    };
  };
}
