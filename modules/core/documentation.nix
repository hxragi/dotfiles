{
  flake.modules = {
    nixos.documentation = {
      documentation = {
        enable = false;
        man = {
          enable = false;
          cache.enable = false;
        };
        doc.enable = false;
        info.enable = false;
        nixos.enable = false;
      };
    };

    homeManager.documentation = {
      manual.manpages.enable = false;
      programs.man.enable = false;
    };
  };
}
