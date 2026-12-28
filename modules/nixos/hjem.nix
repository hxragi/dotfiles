{ pkgs, ... }:
{
  hjem = {
    clobberByDefault = false;
    linker = pkgs.smfh;
  };
}
