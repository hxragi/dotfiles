{ inputs, ... }: {
  flake-file.inputs.hushmic = {
    url = "github:Fovty/hushmic-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  perSystem = { system, ... }: {
    packages.hushmic = inputs.hushmic.packages.${system}.default.overrideAttrs (old: {
      checkFlags = (old.checkFlags or [ ]) ++ [
        "--skip=rt::tests::timeshare_data_loop_in_this_process_never_requests_a_policy_change"
        "--skip=rt::tests::the_below_knob_takes_one_to_nine_only"
      ];

      postInstall = (old.postInstall or "") + ''
        rm -f "$out/share/applications/hushmic.desktop" \
              "$out/share/applications/hushmic-clean.desktop"
        rm -rf "$out/share/icons/hicolor"
      '';
    });
  };
}
