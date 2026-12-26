{
  settings.input = {
    keyboard = {
      xkb = {
        layout = "us,ru";
        options = "grp:win_space_toggle";
      };

      repeat-delay = 400;
      repeat-rate = 25;
      numlock = _: { };
    };

    touchpad = {
      tap = _: { };
      natural-scroll = _: { };
      accel-profile = "flat";
      scroll-method = "two-finger";
      disabled-on-external-mouse = _: { };
    };

    mouse = {
      accel-profile = "flat";
      middle-emulation = _: { };
    };

    focus-follows-mouse = _: {
      props.max-scroll-amount = "0%";
    };
  };
}
