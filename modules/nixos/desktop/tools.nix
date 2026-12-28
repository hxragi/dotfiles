# Userland CLI utilities: yazi (+ `yy` cwd wrapper), pay-respects, worktrunk, nix-index.
{
  pkgs,
  ...
}:
{
  programs = {
    yazi = {
      enable = true;
      settings.yazi.mgr.show_hidden = true;
    };

    fish.interactiveShellInit = ''
      function yy --description "Open yazi and cd into the last visited directory on exit"
        set -l tmp (mktemp -t "yazi-cwd.XXXXXX")
        yazi $argv --cwd-file="$tmp"
        if set -l cwd (command cat -- "$tmp"); and [ -n "$cwd" ]; and [ "$cwd" != "$PWD" ]
          builtin cd -- "$cwd"
        end
        rm -f -- "$tmp"
      end
    '';

    pay-respects = {
      enable = true;
      aiIntegration = false;
    };

    command-not-found.enable = false;
    nix-index = {
      enable = true;
      enableFishIntegration = true;
    };
  };

  environment.systemPackages = [
    pkgs.worktrunk
  ];
}
