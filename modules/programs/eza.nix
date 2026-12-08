{ flake.modules.homeManager.eza = { pkgs, ... }: { home.packages = [ pkgs.eza ]; }; }
