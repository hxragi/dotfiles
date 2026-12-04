{ pkgs, ... }:
let
  customVencord = pkgs.vencord.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      mkdir -p src/userplugins
      cp -r ${./plugins/fillerWordsWarning} src/userplugins/fillerWordsWarning
    '';
  });
in
{
  programs.vesktop = {
    enable = true;
    package = pkgs.vesktop.override {
      vencord = customVencord;
    };
    vencord.useSystem = true;
  };
}
