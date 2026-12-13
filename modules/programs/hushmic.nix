{ inputs, ... }: {
  flake.modules.homeManager.hushmic =
    { lib, pkgs, ... }:
    let
      hushmic = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.hushmic;
    in
    {
      home.packages = [ hushmic ];

      # Keep the virtual microphone as the system-wide default input, and
      # keep HushMic a background service without tray/autostart leftovers.
      # `config set` writes the file when the service is not running yet
      # (boot/switch) and applies live when it is.
      home.activation.hushmicSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        ${lib.getExe hushmic} config set set_default true || true
        ${lib.getExe hushmic} config set tray false || true
        ${lib.getExe hushmic} config set notifications false || true
        ${lib.getExe hushmic} config set autostart false || true
      '';

      systemd.user.services.hushmic = {
        Unit = {
          Description = "HushMic noise-suppression virtual microphone";
          Documentation = "https://github.com/Fovty/hushmic";
          After = [
            "pipewire.service"
            "wireplumber.service"
          ];
          Wants = [ "pipewire.service" ];
        };

        Service = {
          ExecStart = "${lib.getExe hushmic} --headless";
          Restart = "on-failure";
          RestartPreventExitStatus = 3;
          RestartSec = 3;
          KillMode = "mixed";
          TimeoutStopSec = 25;
          Slice = "session.slice";
        };

        Install.WantedBy = [ "default.target" ];
      };
    };
}
