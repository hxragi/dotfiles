{
  programs.fish.shellAliases = {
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
    ps = "procs";
  };
}
