{
  customPackages,
  palette,
  pkgs,
  user,
  ...
}:
let
  c = palette.colors;
  vagueTheme = pkgs.writeText "vague.theme.css" ''
    /**
     * @name Vague Dark
     * @description Vague dark base16 palette matching modules/desktop/_palette.nix
     * @author hxragi
     * @version 1.0.0
     */

    :root,
    .theme-dark,
    .theme-light,
    html.theme-dark {
      --vague-base00: #${c.base00};
      --vague-base01: #${c.base01};
      --vague-base02: #${c.base02};
      --vague-base03: #${c.base03};
      --vague-base04: #${c.base04};
      --vague-base05: #${c.base05};
      --vague-base06: #${c.base06};
      --vague-base07: #${c.base07};
      --vague-base08: #${c.base08};
      --vague-base09: #${c.base09};
      --vague-base0A: #${c.base0A};
      --vague-base0B: #${c.base0B};
      --vague-base0C: #${c.base0C};
      --vague-base0D: #${c.base0D};
      --vague-base0E: #${c.base0E};
      --vague-base0F: #${c.base0F};

      --font-primary: "${palette.fonts.sansSerif}", "${palette.fonts.emoji}", sans-serif;
      --font-display: "${palette.fonts.sansSerif}", "${palette.fonts.emoji}", sans-serif;
      --font-code: "${palette.fonts.monospace}", monospace;

      --background-primary: var(--vague-base00);
      --background-secondary: var(--vague-base01);
      --background-secondary-alt: var(--vague-base01);
      --background-tertiary: var(--vague-base00);
      --background-accent: var(--vague-base02);
      --background-floating: var(--vague-base01);
      --background-base-lowest: var(--vague-base00);
      --background-base-lower: var(--vague-base00);
      --background-base-low: var(--vague-base01);
      --background-surface-high: var(--vague-base01);
      --background-surface-higher: var(--vague-base02);
      --background-surface-highest: var(--vague-base02);
      --background-mentioned: rgba(110, 148, 178, 0.14);
      --background-mentioned-hover: rgba(110, 148, 178, 0.22);
      --background-message-hover: rgba(37, 37, 48, 0.45);
      --background-modifier-hover: rgba(37, 37, 48, 0.55);
      --background-modifier-active: rgba(37, 37, 48, 0.8);
      --background-modifier-selected: var(--vague-base02);
      --background-modifier-accent: rgba(96, 96, 121, 0.35);

      --channeltextarea-background: var(--vague-base01);
      --channels-default: var(--vague-base04);
      --chat-background: var(--vague-base00);
      --input-background: var(--vague-base01);
      --modal-background: var(--vague-base01);
      --modal-footer-background: var(--vague-base00);

      --text-normal: var(--vague-base05);
      --text-default: var(--vague-base05);
      --text-muted: var(--vague-base04);
      --text-link: var(--vague-base0D);
      --text-positive: var(--vague-base0B);
      --text-warning: var(--vague-base0A);
      --text-danger: var(--vague-base08);
      --text-brand: var(--vague-base0E);
      --header-primary: var(--vague-base07);
      --header-secondary: var(--vague-base06);

      --interactive-normal: var(--vague-base06);
      --interactive-hover: var(--vague-base07);
      --interactive-active: var(--vague-base07);
      --interactive-muted: var(--vague-base03);

      --brand-experiment: var(--vague-base0D);
      --brand-experiment-500: var(--vague-base0D);
      --brand-experiment-560: #5d82a0;
      --brand-experiment-600: #4f708b;
      --status-positive: var(--vague-base0B);
      --status-warning: var(--vague-base0A);
      --status-danger: var(--vague-base08);

      --border-subtle: rgba(96, 96, 121, 0.28);
      --border-faint: rgba(96, 96, 121, 0.16);
      --scrollbar-thin-thumb: var(--vague-base02);
      --scrollbar-auto-thumb: var(--vague-base02);
      --scrollbar-auto-track: transparent;
    }
  '';

  themesJson = builtins.toJSON { active = "vague.theme.css"; };

  setupScript = pkgs.writeShellScript "discord-phoenix-theme" ''
    dir="/home/${user}/.local/share/discord-phoenix/sunbird"
    mkdir -p "$dir/themes"
    ln -sf ${vagueTheme} "$dir/themes/vague.theme.css"
    printf '%s\n' '${themesJson}' > "$dir/themes.json"
  '';
in
{
  environment.systemPackages = [ customPackages.discord-phoenix ];

  systemd.user.services.discord-phoenix-theme = {
    description = "Configure Discord Phoenix (Sunbird) Vague theme";
    wantedBy = [ "default.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = setupScript;
    };
  };
}
