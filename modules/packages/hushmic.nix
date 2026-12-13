{ inputs, ... }: {
  flake-file.inputs.hushmic = {
    url = "github:Fovty/hushmic-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  perSystem = { system, ... }: {
    packages.hushmic = inputs.hushmic.packages.${system}.default.overrideAttrs (old: {
      # The build sandbox schedules the test process with SCHED_IDLE rather
      # than SCHED_OTHER, which breaks one rt test; the other then fails on
      # the poisoned ENV mutex.
      checkFlags = (old.checkFlags or [ ]) ++ [
        "--skip=rt::tests::timeshare_data_loop_in_this_process_never_requests_a_policy_change"
        "--skip=rt::tests::the_below_knob_takes_one_to_nine_only"
      ];

      # Only the headless service is used here: keep the binary and models,
      # but do not register a desktop app or the "Clean with HushMic" menu.
      postInstall = (old.postInstall or "") + ''
        rm -f "$out/share/applications/hushmic.desktop" \
              "$out/share/applications/hushmic-clean.desktop"
        rm -rf "$out/share/icons/hicolor"
      '';
    });
  };
}
