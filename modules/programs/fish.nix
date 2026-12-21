{
  flake.modules = {
    nixos.fish = {
      programs.fish = {
        enable = true;
        generateCompletions = false;
      };
    };

    homeManager.fish = { pkgs, ... }: {
      imports = [ ./_fish/hydro.nix ];

      programs.fish = {
        enable = true;

        interactiveShellInit = ''
          set fish_greeting ""
        '';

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

        functions = {
          take = {
            description = "Create directory and enter it";
            body = ''
              mkdir -p $argv[1]; and cd $argv[1]
            '';
          };

          extract = {
            description = "Extract common archive formats";
            body = ''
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
            '';
          };
        };

        plugins = [
          {
            name = "hydro";
            src = pkgs.runCommand "hydro-no-git-error" { } ''
              cp -r ${pkgs.fishPlugins.hydro.src} $out
              chmod -R u+w $out
              substituteInPlace $out/conf.d/hydro.fish \
                --replace-quiet "command git" "command -sq git; and command git"
            '';
          }
        ];
      };
    };
  };
}
