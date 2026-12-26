{
  customPackages,
  pkgs,
  sources,
  ...
}:
{
  imports = [
    (sources.nix-index-database + "/nixos-module.nix")
  ];

  programs.command-not-found.enable = false;
  programs.nix-index-database.comma.enable = true;

  environment.systemPackages =
    (builtins.attrValues {
      inherit (pkgs)
        bluetui
        delta
        docker-compose
        dua
        dysk
        fd
        fzf
        gh
        jaq
        ouch
        ripgrep
        tree
        ;
    })
    ++ [ customPackages.superseedr ];
}
