{
  flake.modules.homeManager.cli-tools = { pkgs, ... }: {
    home.packages = [
      pkgs.ouch
      pkgs.bluetui
      pkgs.dua
      pkgs.dysk
      (pkgs.llama-cpp.override { cudaSupport = true; })
    ];
  };
}
