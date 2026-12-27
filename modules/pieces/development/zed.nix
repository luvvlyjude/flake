{
  flake.homeModules.zed =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib) getExe;
    in
    {
      programs.zed-editor = {
        enable = true;

        installRemoteServer = true;

        mutableUserSettings = false;

        extensions = [
          "basher"
          "dark-oled"
          "lua"
          "nix"
          "toml"
        ];

        userKeymaps = [
          {
            context = "VimControl && !menu";
            unbind = {
              ctrl-q = "vim::ToggleVisualBlock";
            };
          }
          {
            context = "Editor && showing_completions";
            unbind = {
              shift-enter = "editor::ConfirmCompletionReplace";
            };
          }
        ];

        userSettings = {
          base_keymap = "VSCode";
          vim_mode = true;
          vim.use_smartcase_find = true;
          middle_click_paste = false;
          autosave = "on_focus_change";

          theme = "Dark OLED";
          theme_overrides."Dark OLED" = {
            "border" = "#350030";
            "border.focused" = "#350030";
            "border.selected" = "#350030";
            "border.variant" = "#350030";
            "elevated_surface.background" = "#000000";
            "ghost_element.selected" = "#350030";
            "pane.focused_border" = "#350030";
            "pane_group.border" = "#350030";
            "panel.focused_border" = "#350030";
            "tab.active_background" = "#350030";
            "terminal.background" = "#000000";
          };
          colorize_brackets = true;

          relative_line_numbers = "enabled";
          vertical_scroll_margin = 10;
          wrap_guides = [ 100 ];

          diagnostics.inline.enabled = true;
          diff_view_style = "unified";
          sticky_scroll.enabled = true;

          tabs = {
            file_icons = true;
            git_status = true;
          };

          agent = {
            dock = "left";
            terminal_init_command = getExe config.programs.claude-code.finalPackage;
          };
          project_panel = {
            dock = "right";
          };
          outline_panel = {
            dock = "right";
          };
          collaboration_panel = {
            dock = "right";
          };
          git_panel = {
            dock = "right";
          };

          languages = {
            "C++" = {
              format_on_save = "on";
              tab_size = 2;
              wrap_guides = [ 80 ];
            };

            Lua = {
              formatter.external = {
                command = getExe pkgs.stylua;
                arguments = [
                  "--search-parent-directories"
                  "--stdin-filepath"
                  "{buffer_path}"
                  "-"
                ];
              };
              format_on_save = "on";
            };

            Nix = {
              formatter.external = {
                command = getExe pkgs.nixfmt;
              };
              format_on_save = "on";
              language_servers = [
                "!nil"
                "nixd"
                "..."
              ];
              tab_size = 2;
              wrap_guides = [ 100 ];
            };

            Python.language_servers = [
              "ty"
              "!basedpyright"
              "..."
            ];
          };

          title_bar = {
            show_sign_in = false;
          };

          which_key = {
            enabled = true;
            delay_ms = 750;
          };

          edit_predictions.provider = "none";

          telemetry = {
            diagnostics = false;
            metrics = false;
            anthropic_retention = false;
          };
        };
      };
    };
}
