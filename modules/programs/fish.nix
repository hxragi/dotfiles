{ inputs, ... }:
let
  mkWrappedFish =
    { config, pkgs }:
    let
      hydroConfig = import ./_fish/hydro.nix config.my.theme.colors;
    in
    inputs.nix-wrapper-modules.wrappers.fish.wrap [
      { inherit pkgs; }
      {
        shellAliases = {
          ls = "eza --icons --group-directories-first";
          ll = "eza -l --icons --group-directories-first";
          la = "eza -a --icons --group-directories-first";
          lla = "eza -la --icons --group-directories-first";
          tree = "eza --tree --icons";
          cat = "bat --style=plain";
          less = "ov";
          grep = "rg";
          find = "fd";
          du = "dua";
          df = "dysk";
        };

        plugins = [
          pkgs.fishPlugins.hydro
        ];

        configFile.content = ''
          ${hydroConfig}

          if status is-interactive
              set fish_greeting ""
              set -g fish_history fish
              type -q direnv; and direnv hook fish | source
              type -q zoxide; and zoxide init fish --cmd cd | source
          end

          function take --description "Create directory and enter it"
              mkdir -p $argv[1]; and cd $argv[1]
          end

          function extract --description "Extract common archive formats"
              if test (count $argv) -eq 0
                  echo "Usage: extract <archive_file>"
                  return 1
              end

              for file in $argv
                  if not test -f "$file"
                      echo "extract: '$file' is not a valid file"
                      continue
                  end

                  ouch decompress "$file"
              end
          end
        '';
      }
    ];
in
{
  flake.modules = {
    nixos.fish = { config, pkgs, ... }: {
      programs.fish = {
        enable = true;
        generateCompletions = false;
        package = mkWrappedFish { inherit config pkgs; };
      };
    };

    homeManager.fish = { config, pkgs, ... }: {
      home.packages = [ (mkWrappedFish { inherit config pkgs; }) ];
    };
  };
}
