{ lib }:
{
  # Build a flake app from a package.
  mkApp =
    pkg:
    let
      mainProgram = pkg.meta.mainProgram or pkg.pname or (lib.getName pkg);
    in
    {
      type = "app";
      program = lib.getExe' pkg mainProgram;
    };

  # Wrap a package with injected PATH entries, env vars, and/or flags.
  mkWrappedPackage = import ./mk-wrapped-package.nix;

  # Return regular .nix files in a directory, excluding default.nix.
  nixFiles =
    dir:
    let
      entries = builtins.readDir dir;
    in
    map (name: dir + "/${name}") (
      builtins.sort builtins.lessThan (
        builtins.filter (
          name: entries.${name} == "regular" && lib.hasSuffix ".nix" name && name != "default.nix"
        ) (builtins.attrNames entries)
      )
    );

  # Validate host metadata. Throws on schema violations; returns meta.
  validateHostMeta =
    name: meta:
    let
      allowedSystems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      allowedRoles = [
        "workstation"
        "server"
      ];
      allowedAttrs = [
        "system"
        "role"
        "board"
        "image"
      ];
      optionalNullOrString =
        attr: (!(meta ? ${attr})) || meta.${attr} == null || builtins.isString meta.${attr};
      unknownAttrs = builtins.filter (attr: !(builtins.elem attr allowedAttrs)) (builtins.attrNames meta);
    in
    assert lib.assertMsg (
      builtins.match "[a-z][a-z0-9-]*" name != null
    ) "host '${name}': name must match [a-z][a-z0-9-]*";
    assert lib.assertMsg (builtins.isAttrs meta) "host '${name}': metadata must be an attrset";
    assert lib.assertMsg (
      meta ? system && builtins.isString meta.system && builtins.elem meta.system allowedSystems
    ) "host '${name}': system must be one of ${lib.concatStringsSep ", " allowedSystems}";
    assert lib.assertMsg (
      meta ? role && builtins.isString meta.role && builtins.elem meta.role allowedRoles
    ) "host '${name}': role must be one of ${lib.concatStringsSep ", " allowedRoles}";
    assert lib.assertMsg (optionalNullOrString "board")
      "host '${name}': board must be null, a string, or omitted";
    assert lib.assertMsg (optionalNullOrString "image")
      "host '${name}': image must be null, a string, or omitted";
    assert lib.assertMsg (
      unknownAttrs == [ ]
    ) "host '${name}': unknown metadata attributes: ${lib.concatStringsSep ", " unknownAttrs}";
    meta;

  # Read host metadata entries from hosts/<name>/meta.nix.
  readHostMetas =
    hostsDir:
    let
      entries = if builtins.pathExists hostsDir then builtins.readDir hostsDir else { };
      names = builtins.sort builtins.lessThan (
        builtins.filter (name: entries.${name} == "directory") (builtins.attrNames entries)
      );
    in
    lib.genAttrs names (
      name:
      let
        metaPath = hostsDir + "/${name}/meta.nix";
      in
      if builtins.pathExists metaPath then import metaPath else throw "host '${name}': missing meta.nix"
    );
}
