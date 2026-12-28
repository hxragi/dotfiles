pkgs:
{
  pkg,
  name ? "${pkgs.lib.getName pkg}-wrapped",
  extraPackages ? [ ],
  extraEnv ? { },
  extraFlags ? [ ],
}:
let
  inherit (pkgs) lib;
  bin = pkg.meta.mainProgram or (lib.getName pkg);
  args =
    lib.optionals (extraPackages != [ ]) [
      "--prefix"
      "PATH"
      ":"
      (lib.makeBinPath extraPackages)
    ]
    ++ lib.concatLists (
      lib.mapAttrsToList (n: v: [
        "--set"
        n
        v
      ]) extraEnv
    )
    ++ lib.concatLists (
      map (flag: [
        "--add-flags"
        flag
      ]) extraFlags
    );
in
pkgs.symlinkJoin {
  inherit name;
  paths = [ pkg ];
  nativeBuildInputs = [ pkgs.makeBinaryWrapper ];
  postBuild = lib.optionalString (args != [ ]) ''
    wrapProgram "$out/bin/${bin}" ${lib.escapeShellArgs args}
  '';
  meta = pkg.meta or { } // {
    mainProgram = bin;
  };
}
