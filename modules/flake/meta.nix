{ lib, ... }: {
  options.meta.user = lib.mkOption {
    type = lib.types.str;
    default = "hxragi";
    description = "Primary system and Home Manager user.";
  };
}
