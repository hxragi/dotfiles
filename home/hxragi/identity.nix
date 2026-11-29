{ user, ... }:
{
  home = {
    username = user;
    homeDirectory = "/home/${user}";
    stateVersion = "26.05";
  };
}
