{ customPackages, ... }:
{
  environment.systemPackages = [ customPackages.motly-scl ];
}
