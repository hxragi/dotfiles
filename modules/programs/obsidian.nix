{
  flake.modules.homeManager.obsidian =
    { config, pkgs, ... }:
    let
      omnisearch = pkgs.runCommand "obsidian-omnisearch-1.32.0" { } ''
        mkdir -p $out
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/scambier/obsidian-omnisearch/releases/download/1.32.0/main.js";
            hash = "sha256-JzTWTU5IN3P3kh/QcQBzUZVF9yyJ9yyqnpaz6useleo=";
          }
        } $out/main.js
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/scambier/obsidian-omnisearch/releases/download/1.32.0/manifest.json";
            hash = "sha256-Dkj4envOImw5h4J2D1LAuJKqo5bNWnYvSKIAx+d5Ah8=";
          }
        } $out/manifest.json
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/scambier/obsidian-omnisearch/releases/download/1.32.0/styles.css";
            hash = "sha256-xqVrGhj/hn8S67s6E5BgoklwQoHhtEkAP/SHlpYhouY=";
          }
        } $out/styles.css
      '';
      chessboard = pkgs.runCommand "obsidian-chessboard-0.28.0" { } ''
        mkdir -p $out
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/THeK3nger/obsidian-chessboard/releases/download/0.28.0/main.js";
            hash = "sha256-GtuTm5ruhoqoRbpecpcDLGd1TJjlKI/YIJwS9GmPed4=";
          }
        } $out/main.js
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/THeK3nger/obsidian-chessboard/releases/download/0.28.0/manifest.json";
            hash = "sha256-sw2XqTlTXzpCiCiNA+pwj8sUyzL4gZey6RipUy3AtoY=";
          }
        } $out/manifest.json
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/THeK3nger/obsidian-chessboard/releases/download/0.28.0/styles.css";
            hash = "sha256-6guzmMk+gRBpttMHbFtd8hAfVEGZqfzp8UOlaI1I0bo=";
          }
        } $out/styles.css
      '';
    in
    {
      programs.obsidian = {
        enable = true;

        vaults."documents/obsidian".settings = {
          app = {
            trashOption = "none";
            promptDelete = false;
            newFileLocation = "folder";
            newFileFolderPath = "notes";
            showInlineTitle = false;
            readableLineLength = true;
            showLineNumber = false;
            foldHeading = true;
            foldIndent = true;
            strictLineBreaks = false;
            livePreview = true;
            defaultViewMode = "source";
            propertiesInDocument = "visible";
            fontSize = 18;
          };

          corePlugins = [
            "file-explorer"
            "switcher"
            "properties"
            {
              name = "daily-notes";
              settings = {
                folder = "stream";
                format = "YYYY-MM-DD";
                template = "system/templates/daily.md";
              };
            }
            "templates"
            "command-palette"
            "bases"
          ];

          cssSnippets = [
            {
              name = "typography";
              text = ''
                body {
                  font-feature-settings: "tnum";
                }

                .cm-header-1, .cm-header-2, .cm-header-3,
                .markdown-preview-view h1,
                .markdown-preview-view h2,
                .markdown-preview-view h3 {
                  font-weight: 500;
                }
              '';
            }
          ];

          appearance = {
            theme = "obsidian";
            baseFontSize = config.my.theme.fonts.sizes.applications;
            interfaceFontFamily = config.my.theme.fonts.sansSerif.name;
            textFontFamily = config.my.theme.fonts.serif.name;
            monospaceFontFamily = config.my.theme.fonts.monospace.name;
          };

          communityPlugins = [
            omnisearch
            chessboard
          ];

          hotkeys = {
            "app:toggle-left-sidebar" = [
              {
                modifiers = [ "Mod" ];
                key = "b";
              }
            ];
            "daily-notes" = [
              {
                modifiers = [ "Alt" ];
                key = "d";
              }
            ];
            "switcher:open" = [
              {
                modifiers = [ "Mod" ];
                key = "o";
              }
            ];
            "command-palette:open" = [
              {
                modifiers = [ "Mod" ];
                key = "p";
              }
            ];

            "omnisearch:show-modal" = [
              {
                modifiers = [
                  "Mod"
                  "Shift"
                ];
                key = "F";
              }
            ];
          };
        };
      };
    };
}
