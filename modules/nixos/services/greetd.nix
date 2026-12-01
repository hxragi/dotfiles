{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf config.my.desktop.enable {
  services.greetd = {
    enable = true;
    useTextGreeter = true;

    settings.default_session = {
      command = "${lib.getExe pkgs.tuigreet} --remember --remember-session --time --theme 'text=white;time=cyan;container=black;border=magenta;title=magenta;greet=white;prompt=blue;input=white;action=cyan;button=magenta' --cmd ${lib.getExe' config.programs.niri.package "niri-session"}";

      user = "greeter";
    };
  };
}
