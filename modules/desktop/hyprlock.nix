{
  flake.modules.homeManager.hyprlock =
    { config, lib, ... }:
    let
      c = config.my.theme.colors;
      wallpaper = config.my.theme.wallpaper;
      font = config.my.theme.fonts.monospace.name;
    in
    {
      programs.hyprlock = {
        enable = true;

        settings = {
          general.hide_cursor = true;

          background = [
            (
              {
                monitor = "";
                color = "rgb(${c.background})";
              }
              // lib.optionalAttrs (wallpaper != null) {
                path = "${wallpaper}";
                blur_passes = 2;
                blur_size = 5;
              }
            )
          ];

          label = [
            {
              monitor = "";
              text = "$TIME";
              color = "rgb(${c.on_surface})";
              font_size = 42;
              font_family = font;
              position = "0, 76";
              halign = "center";
              valign = "center";
            }
          ];

          input-field = [
            {
              monitor = "";
              size = "280, 48";
              outline_thickness = 2;
              dots_size = 0.25;
              dots_spacing = 0.2;
              dots_center = true;
              outer_color = "rgb(${c.primary})";
              inner_color = "rgb(${c.surface_container_high})";
              font_color = "rgb(${c.on_surface})";
              fade_on_empty = false;
              placeholder_text = "";
              hide_input = false;
              check_color = "rgb(${c.primary})";
              fail_color = "rgb(${c.error})";
              fail_text = "<i>$FAIL ($ATTEMPTS)</i>";
              capslock_color = "rgb(${c.tertiary})";
              position = "0, 0";
              halign = "center";
              valign = "center";
            }
          ];
        };
      };
    };
}
