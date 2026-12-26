{
  fish,
  fishPlugins,
  palette,
  runCommand,
  symlinkJoin,
  writeTextDir,
  ...
}:
let
  c =
    palette.colors or {
      base03 = "666666";
      base07 = "ffffff";
      base08 = "ff8080";
      base0B = "99ffe4";
      base0E = "ffc799";
    };

  hydroPlugin = runCommand "hydro-no-git-error" { } ''
    mkdir -p $out/share/fish/vendor_conf.d $out/share/fish/vendor_functions.d
    cp -r ${fishPlugins.hydro.src}/conf.d/* $out/share/fish/vendor_conf.d/
    cp -r ${fishPlugins.hydro.src}/functions/* $out/share/fish/vendor_functions.d/
    chmod -R u+w $out
    substituteInPlace $out/share/fish/vendor_conf.d/hydro.fish \
      --replace-quiet "command git" "command -sq git; and command git"
  '';

  hydroConfig = writeTextDir "share/fish/vendor_conf.d/hydro-config.fish" ''
    set -g fish_greeting ""

    set -g hydro_color_pwd ${c.base07}
    set -g hydro_color_git ${c.base0E}
    set -g hydro_color_error ${c.base08}
    set -g hydro_color_prompt ${c.base0B}
    set -g hydro_color_duration ${c.base03}

    set -g hydro_symbol_prompt "❯"
    set -g hydro_cmd_duration_threshold 2000

    alias ls="eza --icons --group-directories-first"
    alias ll="eza -l --icons --group-directories-first"
    alias la="eza -a --icons --group-directories-first"
    alias lla="eza -la --icons --group-directories-first"
    alias tree="eza --tree --icons"
    alias cat="bat --style=plain"
    alias less="ov"
    alias grep="rg"
    alias find="fd"
    alias du="dua"
    alias df="dysk"

    command -sq direnv; and direnv hook fish | source
    command -sq zoxide; and zoxide init fish | source
    fish_add_path -m ~/.local/bin ~/.local/share/cargo/bin
  '';

  takeFn = writeTextDir "share/fish/vendor_functions.d/take.fish" ''
    function take --description "Create directory and enter it"
        mkdir -p $argv[1]; and cd $argv[1]
    end
  '';

  extractFn = writeTextDir "share/fish/vendor_functions.d/extract.fish" ''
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
in
symlinkJoin {
  name = "fish-wrapped";
  paths = [
    fish
    hydroPlugin
    hydroConfig
    takeFn
    extractFn
  ];
  passthru = {
    inherit (fish) shellPath;
  };
}
