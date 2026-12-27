{ inputs, ... }:
{
  flake.homeModules.claude =
    {
      config,
      lib,
      osConfig,
      pkgs,
      sandboxed,
      ...
    }:
    let
      inherit (lib) genAttrs getExe getExe';
      llm-packages = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};

      configDir = "${config.home.homeDirectory}/.claude";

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
      programs.claude-code = {
        enable = true;
        package = sandboxed llm-packages.claude-code [
          "--allow ${configDir}"
          "--allow-file ${configDir}.json"
          "--read-file ${osConfig.sops.secrets."context7/api-key".path}"
        ];
        # keep the upstream location instead of the 26.11 XDG default
        inherit configDir;

        settings = {
          awaySummaryEnabled = false;
          disableClaudeAiConnectors = true;
          permissions = {
            # nono is the guard
            defaultMode = "bypassPermissions";
            deny = [
              "Bash(git commit *)"
              "Bash(git -C * commit *)"
              "Bash(git push *)"
              "Bash(git -C * push *)"
              "Bash(nh *)"
              "Bash(nixos-rebuild *)"
            ];
          };
          skipDangerousModePermissionPrompt = true;
          spinnerTipsEnabled = false;
          syncClaudeAiSkills = false;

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
      ];
    };
}
