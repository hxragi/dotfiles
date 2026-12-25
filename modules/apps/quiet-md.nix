{ customPackages, ... }:
{
  environment.systemPackages = [ customPackages.quiet-md ];
}
