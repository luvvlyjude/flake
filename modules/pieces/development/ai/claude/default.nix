{ inputs, ... }:
{
  flake.homeModules.claude =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib) genAttrs getExe getExe';
      llm-packages = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};

      workspace = "${config.xdg.stateHome}/claude/workspace";

      toLang = lang: exts: genAttrs exts (_: lang);

      # icons colored like the bash PS1 in ../../../general/bash.nix
      statusline = pkgs.writeShellApplication {
        name = "claude-statusline";
        runtimeInputs = [ pkgs.jq ];
        text = ''
          IFS=$'\t' read -r model effort project ctx five < <(jq -r '[
            .model.display_name,
            (.effort.level // "-"),
            (.workspace.project_dir | split("/") | last),
            "\(.context_window.used_percentage // 0 | floor)%",
            (.rate_limits.five_hour.used_percentage | if . then "\(floor)%" else "-" end)
          ] | @tsv')
          seg() { printf '\033[1;38;5;53m%s \033[0;38;2;255;255;255m%s\033[0m ' "$1" "$2"; }
          seg 🤖 "$model"
          seg 🧠 "$effort"
          seg 📁 $'\033[1m'"$project"
          seg 📊 "$ctx"
          seg ⏳ "$five"
        '';
      };
    in
    {
      systemd.user.tmpfiles.rules = [ "d ${workspace} 0700 - - 7d" ];

      programs.claude-code = {
        enable = true;
        package = llm-packages.claude-code;
        # keep the upstream location instead of the 26.11 XDG default
        configDir = "${config.home.homeDirectory}/.claude";

        # sandbox and permissions are added to this module from the files next to this one
        settings = {
          awaySummaryEnabled = false;
          disableClaudeAiConnectors = true;
          spinnerTipsEnabled = false;
          syncClaudeAiSkills = false;

          env.TMPDIR = workspace;

          statusLine = {
            type = "command";
            command = getExe statusline;
          };

          theme = "dark-ansi";
        };

        enableMcpIntegration = true;

        plugins = {
          classifier = "${inputs.classifier-dev}/plugins/classifier";
          humanizer = "${inputs.humanizer}";
        };

        lspServers = {
          clangd = {
            command = getExe' pkgs.clang-tools "clangd";
            extensionToLanguage = toLang "cpp" [
              ".cc"
              ".cpp"
              ".h"
              ".hpp"
            ];
          };

          nixd = {
            command = getExe pkgs.nixd;
            extensionToLanguage = toLang "nix" [ ".nix" ];
          };
        };
      };

      home.packages = [
        llm-packages.ccusage

        # extra utilities
        pkgs.ripgrep
        pkgs.bubblewrap
        pkgs.socat
      ];
    };
}
