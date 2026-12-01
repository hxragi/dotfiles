{ pkgs }:
let
  rustToolchain = pkgs.rust-bin.stable.latest.default.override {
    extensions = [
      "llvm-tools"
      "rust-analyzer"
      "rust-src"
    ];
  };
in
pkgs.mkShell {
  packages = [
    (pkgs.cargo-llvm-cov.overrideAttrs {
      doCheck = false;
    })
    pkgs.cargo-nextest
    pkgs.clang
    pkgs.wild
    rustToolchain
    pkgs.sccache
    pkgs.sqlx-cli
    pkgs.bacon
  ];

  RUST_BACKTRACE = "1";
  RUSTFLAGS = "-C linker=${pkgs.lib.getExe pkgs.clang} -C link-arg=--ld-path=${pkgs.lib.getExe pkgs.wild}";
  RUSTC_WRAPPER = pkgs.lib.getExe pkgs.sccache;

  LLVM_COV = pkgs.lib.getExe' pkgs.llvmPackages.llvm "llvm-cov";
  LLVM_PROFDATA = pkgs.lib.getExe' pkgs.llvmPackages.llvm "llvm-profdata";
}
