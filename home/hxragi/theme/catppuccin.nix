{
  inputs,
  ...
}:
{
  imports = [
    inputs.catppuccin.homeModules.catppuccin
  ];
  home.pointerCursor.enable = true;
  catppuccin = {
    enable = true;
    autoEnable = true;
    flavor = "mocha";
    accent = "lavender";
    cursors.enable = true;
    kvantum = {
      enable = true;
      apply = true;
    };
  };
}
