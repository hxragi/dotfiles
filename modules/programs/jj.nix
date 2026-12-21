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
          git.executable-path = lib.getExe pkgs.gitMinimal;
          ui = {
            default-command = "log";
            editor = "nvim";
            pager = [
              (lib.getExe pkgs.delta)
              "--navigate"
              "--side-by-side"
            ];
            diff-formatter = ":git";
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
