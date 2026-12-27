{
  # --allow is read and write, --read is read only
  flake.homeModules.nono =
    {
      config,
      lib,
      osConfig,
      pkgs,
      ...
    }:
    {
      _module.args.sandboxed =
        package:
        {
          flags,
          args ? "",
        }:
        pkgs.writeShellApplication {
          name = package.meta.mainProgram;

          runtimeInputs = [
            pkgs.coreutils
            pkgs.nono
            pkgs.python3
            pkgs.ruff
            pkgs.shellcheck
            pkgs.ty
            pkgs.uv
          ];

          runtimeEnv = {
            # skips claude's folder trust popup, undocumented
            CLAUDE_CODE_SANDBOXED = 1;
            NONO_NO_UPDATE_CHECK = true;
          };

          text = ''
            mkdir -p ~/.claude/projects ${config.xdg.configHome}/codex/{memories_v2,sessions}
            exec nono run --silent \
              --allow ~/Projects \
              --allow ~/.cargo \
              --allow ~/.claude/projects \
              --allow ~/.t3 \
              --allow ${config.xdg.cacheHome} \
              --allow ${config.xdg.configHome}/codex/memories_v2 \
              --allow /dev/pts \
              --allow /tmp \
              --allow /var/tmp \
              --allow-file /dev/ptmx \
              --allow-gpu \
              --read ~/.agents \
              --read ${config.xdg.configHome}/codex/sessions \
              --read ~/Downloads \
              --read ~/immich-scripts \
              --read ~/mcsr \
              --read ~/Pictures/Screenshots \
              --read ${config.xdg.configHome}/git \
              --read-file ${osConfig.sops.templates.git-identity.path} \
              --read-file ${osConfig.sops.secrets."context7/api-key".path} \
              --read /etc \
              --read /nix \
              --read /run/current-system \
              --read /sys \
              --read /var \
              ${lib.concatStringsSep " " flags} \
              -- ${lib.getExe package} ${args} "$@"
          '';
        }
        # home-manager picks its claude plugin layout by version
        // {
          inherit (package) version;
        };
    };
}
