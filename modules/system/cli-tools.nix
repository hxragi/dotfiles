{
  customPackages,
  pkgs,
  ...
}:
{
  environment.systemPackages =
    (builtins.attrValues {
      inherit (pkgs)
        bluetui
        delta
        dua
        dysk
        fd
        fzf
        gh
        ouch
        ripgrep
        ;
    })
    ++ [ customPackages.superseedr ];
}
