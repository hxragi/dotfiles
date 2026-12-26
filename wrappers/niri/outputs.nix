{
  settings.outputs = {
    "Xiaomi Corporation Mi Monitor 5833410121393" = {
      mode = "1920x1080@144.106";

      position = _: {
        props = {
          x = 0;
          y = 0;
        };
      };

      scale = 1.0;
      transform = "normal";
      focus-at-startup = _: { };
    };

    "eDP-1" = {
      mode = "1920x1080@144.149";

      position = _: {
        props = {
          x = -1920;
          y = 0;
        };
      };

      scale = 1.0;
      transform = "normal";
    };
  };
}
