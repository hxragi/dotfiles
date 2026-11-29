{
  programs.fish.shellAliases = {
    ls = "command lla -g --icons --sort-dirs-first --no-dotfiles";
    ll = "command lla -l --icons --sort-dirs-first --hide-group --no-dotfiles";
    la = "command lla -g -a --icons --sort-dirs-first";
    lla = "command lla -l -a --icons --sort-dirs-first --hide-group";
    tree = "command lla -t --icons --no-dotfiles";
    cat = "bat --style=plain";
    less = "ov";
    grep = "rg";
    find = "fd";
    du = "dua";
    df = "dysk";
    ps = "procs";
  };
}
