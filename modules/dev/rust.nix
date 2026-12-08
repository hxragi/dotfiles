{ inputs, ... }: {
  flake-file.inputs.rust-overlay = {
    url = "github:oxalica/rust-overlay";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  perSystem =
    { system, ... }:
    let
      rustPkgs = import inputs.nixpkgs {
        inherit system;
        overlays = [ inputs.rust-overlay.overlays.default ];
      };
      rustToolchain = rustPkgs.rust-bin.stable.latest.default.override {
        extensions = [
          "llvm-tools"
          "rust-analyzer"
          "rust-src"
        ];
      };
    in
    {
      devShells.rust = rustPkgs.mkShell {
        packages = [
          rustPkgs.cargo-llvm-cov
          rustPkgs.cargo-nextest
          rustPkgs.clang
          rustPkgs.wild
          rustToolchain
          rustPkgs.sccache
          rustPkgs.sqlx-cli
          rustPkgs.bacon
        ];

        RUST_BACKTRACE = "1";
        RUSTFLAGS = "-C linker=${rustPkgs.lib.getExe rustPkgs.clang} -C link-arg=--ld-path=${rustPkgs.lib.getExe rustPkgs.wild}";
        RUSTC_WRAPPER = rustPkgs.lib.getExe rustPkgs.sccache;

        LLVM_COV = rustPkgs.lib.getExe' rustPkgs.llvmPackages.llvm "llvm-cov";
        LLVM_PROFDATA = rustPkgs.lib.getExe' rustPkgs.llvmPackages.llvm "llvm-profdata";
      };
    };
}
