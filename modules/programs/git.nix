{ inputs, ... }: {
  flake.modules.homeManager.git =
    { lib, pkgs, ... }:
    let
      gitignore = pkgs.writeText "gitignore" ''
        .envrc
        .direnv/
      '';
      deltaBin = lib.getExe pkgs.delta;

      wrappedGit = inputs.nix-wrapper-modules.wrappers.git.wrap (
        [
          { inherit pkgs; }
          {
            package = pkgs.gitMinimal;

            settings = {
              alias = {
                st = "status";
                co = "checkout";
                br = "branch";
                cm = "commit -m";
                lg = "log --oneline --graph --decorate";
              };

              core = {
                editor = "nvim";
                excludesFile = "${gitignore}";
                pager = deltaBin;
              };

              interactive.diffFilter = "${deltaBin} --color-only";

              delta = {
                navigate = true;
                side-by-side = true;
              };

              init.defaultBranch = "main";
              push.autoSetupRemote = true;
              pull.rebase = true;
              fetch.prune = true;
              branch.sort = "-committerdate";
              rerere.enabled = true;
              diff.algorithm = "histogram";
              merge.conflictstyle = "zdiff3";
            };
          }
        ]
        ++ lib.optional (builtins.pathExists "${inputs.private}/wrappers/git.nix") "${inputs.private}/wrappers/git.nix"
      );
    in
    {
      home.packages = [ wrappedGit ];
    };
}
