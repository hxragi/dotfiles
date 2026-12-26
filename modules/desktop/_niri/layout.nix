{
  programs.niri.settings.layout = {
    gaps = 10;

    preset-column-widths = [
      { proportion = 0.33333; }
      { proportion = 0.5; }
      { proportion = 0.66667; }
    ];

    default-column-width.proportion = 0.5;

    border = {
      enable = true;
      width = 1;
      inactive.color = "#252530";
      active.color = "#aeaed1";
    };
    focus-ring.enable = false;
  };
}
