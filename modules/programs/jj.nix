_: {
  flake.modules.homeManager.jj =
    { lib, pkgs, ... }:
    {
      programs.jujutsu = {
        enable = true;
        settings = {
          user = {
            name = "hxragi";
            email = "mixintrace@gmail.com";
          };
          ui = {
            default-command = "log";
            editor = "nvim";
            pager = lib.getExe pkgs.delta;
          };
          aliases = {
            st = [ "status" ];
            cm = [
              "commit"
              "-m"
            ];
            lg = [
              "log"
              "-n"
              "20"
            ];
          };
        };
      };
    };
}
