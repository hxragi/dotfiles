{
  customPackages,
  palette,
  user,
  ...
}:
let
  c = palette.colors;
in
{
  environment.systemPackages = [ customPackages.elaris ];

  users.users.${user}.maid.file.xdg_config."elaris/theme.toml".text = ''
    default = "vague"

    [themes.vague]
    name = "Vague"
    mode = "dark"
    accent = "#${c.base0D}"
    background = "#${c.base00}"
    background_strength = 100

    [themes.vague.overrides]
    window = "#${c.base00}"
    page = "#${c.base00}"
    text = "#${c.base05}"
    text_muted = "#${c.base03}"
    icon = "#${c.base04}"
    accent = "#${c.base0D}"
    separator = "#${c.base02}"
    address_field = "#${c.base01}"
    control_border = "#${c.base02}"
    focus = "#${c.base0D}"
    danger = "#${c.base08}"
    selection = "#${c.base02}"
    hover = "#${c.base01}"
    press = "#${c.base02}"
    tab_active = "#${c.base02}"
    tab_drag = "#${c.base01}"
    overlay_panel = "#${c.base01}"
    overlay_border = "#${c.base02}"
    overlay_selected = "#${c.base02}"
  '';
}
