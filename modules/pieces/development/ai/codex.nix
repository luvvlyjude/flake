{ inputs, ... }:
{
  flake.homeModules.codex =
    {
      config,
      lib,
      pkgs,
      sandboxed,
      ...
    }:
    let
      llm-packages = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      programs.codex = {
        enable = true;
        package = sandboxed llm-packages.codex {
          flags = [
            "--allow ${config.xdg.configHome}/codex"
          ];
          # codex can't save trust to its read-only config
          args = ''-c "projects={\"$(${lib.getExe pkgs.git} rev-parse --show-toplevel 2>/dev/null || pwd)\"={trust_level=\"trusted\"}}"'';
        };

        settings = {
          # nono is the guard
          approval_policy = "never";
          sandbox_mode = "danger-full-access";
          features = {
            daemon_auto_start = false;
            memories = true;
          };
          model_reasoning_effort = "medium";
          project_doc_fallback_filenames = [ "CLAUDE.md" ];

          tui.status_line = [
            "model"
            "reasoning"
            "project-name"
            "context-used"
            "five-hour-limit"
          ];
        };

        rules.default = ''
          prefix_rule(pattern = ["git", ["commit", "push"]], decision = "forbidden")
          prefix_rule(pattern = [["nh", "nixos-rebuild"]], decision = "forbidden")
        '';

        enableMcpIntegration = true;

        plugins = [
          "${inputs.classifier-dev}/plugins/classifier"
          "${inputs.humanizer}"
        ];
      };
    };
}
