{
  palette,
  user,
  ...
}:
let
  c = palette.colors;
  font = palette.fonts.sansSerif;
in
{
  users.users.${user}.maid.file.xdg_config."hypr/hyprlock.conf".text = ''
    general {
      hide_cursor = true
    }

    background {
      monitor =
      path = ${palette.wallpaper}
      blur_passes = 2
      blur_size = 5
    }

    label {
      monitor =
      text = $TIME
      color = rgb(${c.base05})
      font_size = 42
      font_family = ${font}
      position = 0, 80
      halign = center
      valign = center
    }

    input-field {
      monitor =
      size = 240, 48
      outline_thickness = 2
      dots_size = 0.25
      dots_spacing = 0.2
      dots_center = true
      outer_color = rgb(${c.base07})
      inner_color = rgb(${c.base02})
      font_color = rgb(${c.base05})
      fade_on_empty = false
      placeholder_text =
      hide_input = false
      check_color = rgb(${c.base07})
      fail_color = rgb(${c.base08})
      fail_text = <i>$FAIL ($ATTEMPTS)</i>
      capslock_color = rgb(${c.base0A})
      position = 0, -20
      halign = center
      valign = center
    }
  '';
}
