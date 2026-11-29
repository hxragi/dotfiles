{ inputs, ... }:
{
  perSystem =
    { pkgs, ... }:
    let
      localPkgs = pkgs.extend (import ../overlays);
    in
    {
      packages = {
        inherit (localPkgs) dota2-mod-manager superseedr;

        neovim = inputs.nix-wrapper-modules.wrappers.neovim.wrap [
          { inherit pkgs; }
          ../wrappers/neovim
        ];

        fish = inputs.nix-wrapper-modules.wrappers.fish.wrap [
          { inherit pkgs; }
          ../wrappers/fish
        ];
      };
    };
}
