{
  lib,
  self,
  ...
}:
let
  localLib = import ../../lib { inherit lib; };
  rawHostMeta = localLib.readHostMetas ../../hosts;
  hostMeta = lib.mapAttrs localLib.validateHostMeta rawHostMeta;
  hostNames = builtins.attrNames hostMeta;
in
{
  perSystem =
    { pkgs, ... }:
    let
      src = lib.cleanSource self.outPath;
    in
    {
      checks = {
        no-flake-nixconfig = pkgs.runCommandLocal "no-flake-nixconfig" { } ''
          if grep -q 'nixConfig' ${src}/flake.nix; then
            echo "flake.nix must not define nixConfig" >&2
            exit 1
          fi
          touch "$out"
        '';

        host-metadata-assertions =
          assert hostNames != [ ];
          assert lib.all (name: hostMeta.${name}.system != "") hostNames;
          assert lib.all (name: hostMeta.${name}.role != "") hostNames;
          pkgs.runCommandLocal "host-metadata-assertions"
            {
              hostCount = builtins.toString (builtins.length hostNames);
              hostNames = lib.concatStringsSep " " hostNames;
            }
            ''
              echo "host configurations: $hostCount ($hostNames)"
              touch "$out"
            '';

        fmt =
          pkgs.runCommandLocal "fmt-check"
            {
              nativeBuildInputs = [
                pkgs.findutils
                pkgs.nixfmt
              ];
            }
            ''
              cp -r ${src} src
              chmod -R u+w src
              cd src
              find . -type f -name '*.nix' -print0 | xargs -0 nixfmt --check
              touch "$out"
            '';

        statix =
          pkgs.runCommandLocal "statix-check"
            {
              nativeBuildInputs = [ pkgs.statix ];
            }
            ''
              cp -r ${src} src
              chmod -R u+w src
              cd src
              statix check .
              touch "$out"
            '';

        deadnix =
          pkgs.runCommandLocal "deadnix-check"
            {
              nativeBuildInputs = [ pkgs.deadnix ];
            }
            ''
              cp -r ${src} src
              chmod -R u+w src
              cd src
              deadnix --fail .
              touch "$out"
            '';

        betterleaks =
          pkgs.runCommandLocal "betterleaks-check"
            {
              nativeBuildInputs = [ pkgs.betterleaks ];
            }
            ''
              cp -r ${src} src
              chmod -R u+w src
              cd src
              rm -f state/run.log
              betterleaks dir .
              touch "$out"
            '';
      };
    };
}
