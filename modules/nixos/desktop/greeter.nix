# Primary login greeter: noctalia-greeter (via stock greetd + noctalia-greeter module).
# Uses constrained Polkit appearance sync (`org.noctalia.greeter.sync-appearance`).
# Theme, cursor, and wallpaper settings belong in modules/theme/ (no hardcoded duplicates).
{
  config,
  lib,
  ...
}:
{
  services.displayManager.noctalia-greeter = {
    enable = true;
    # Allow the primary local user (when defined) to sync appearance-only state
    # without admin auth via Polkit (subject.local && subject.active).
    passwordlessSyncUsers = lib.mkDefault (
      lib.optional (lib.hasAttr "hxragi" config.users.users) "hxragi"
    );
  };

  # Explicitly keep regreet fallback disabled.
  services.displayManager.regreet.enable = false;
}
