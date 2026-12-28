# Patched antigravity CLI (`agy`) fetched from jacopone/antigravity-nix.
{
  lib,
  pkgs,
}:
let
  antigravitySrc = pkgs.fetchFromGitHub {
    owner = "jacopone";
    repo = "antigravity-nix";
    rev = "96528ada851e8534fc944cc55f23997b40bc2603";
    hash = "sha256-hPENOGk7noiX1nF/G2NRNDRwJ5DC8BpiI7eGkkADpjw=";
  };
in
(pkgs.callPackage (antigravitySrc + "/pkgs/cli.nix") { }).overrideAttrs (oldAttrs: {
  postFixup = (oldAttrs.postFixup or "") + ''
    BIN="$out/libexec/agy"
    [ -f "$BIN" ] || BIN="$out/bin/agy"

    if [ -f "$BIN" ]; then
      ${lib.getExe pkgs.python3} -c "
    import re, sys
    with open('$BIN', 'rb') as f:
        data = f.read()

    search = rb'\x48\x85\xc9\x0f\x84.{4}\x80\x79\x08\x00\x0f\x85.{4}\x48\x89\xc8\x90?\xe8'
    m = re.search(search, data, re.DOTALL)
    if not m:
        print('Signature NOT found in binary')
        sys.exit(1)

    offset = m.start()
    data_ba = bytearray(data)
    data_ba[offset+9:offset+13] = b'\x48\x85\xc9\x90'

    with open('$BIN', 'wb') as f:
        f.write(data_ba)
    print('Patch applied successfully at offset', hex(offset))
    "
    else
      echo "Binary not found at $BIN"
      ls -la "$out/bin/" || true
      exit 1
    fi
  '';

  dontPatchELF = true;
})
