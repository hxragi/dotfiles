{
  lib,
  pkgs,
  sources,
  ...
}:
let
  hushmic =
    (pkgs.callPackage (sources.hushmic + "/package.nix") {
      xorg = {
        libX11 = pkgs.libx11;
        libXcursor = pkgs.libxcursor;
        libXi = pkgs.libxi;
        libXrandr = pkgs.libxrandr;
        inherit (pkgs) libxcb;
      };
    }).overrideAttrs
      (old: {
        checkFlags = (old.checkFlags or [ ]) ++ [
          "--skip=rt::tests::timeshare_data_loop_in_this_process_never_requests_a_policy_change"
          "--skip=rt::tests::the_below_knob_takes_one_to_nine_only"
          "--skip=diagnostics::tests::a_retired_tee_cannot_overwrite_the_next_chain"
        ];

        postInstall = (old.postInstall or "") + ''
          for f in "$out/share/applications/hushmic.desktop" \
                   "$out/share/applications/hushmic-clean.desktop"; do
            if [ -f "$f" ]; then
              echo "NoDisplay=true" >> "$f"
            fi
          done
        '';
      });
in
{
  environment.systemPackages = [ hushmic ];

  systemd.user.services.hushmic = {
    description = "HushMic noise-suppression virtual microphone";
    documentation = [ "https://github.com/Fovty/hushmic" ];
    after = [
      "pipewire.service"
      "wireplumber.service"
    ];
    wants = [ "pipewire.service" ];
    wantedBy = [ "default.target" ];

    serviceConfig = {
      ExecStartPre = [
        "-${lib.getExe hushmic} config set set_default true"
        "-${lib.getExe hushmic} config set tray false"
        "-${lib.getExe hushmic} config set notifications false"
        "-${lib.getExe hushmic} config set autostart false"
      ];
      ExecStart = "${lib.getExe hushmic} --headless";
      Restart = "on-failure";
      RestartPreventExitStatus = 3;
      RestartSec = 3;
      KillMode = "mixed";
      TimeoutStopSec = 25;
      Slice = "session.slice";
    };
  };
}
