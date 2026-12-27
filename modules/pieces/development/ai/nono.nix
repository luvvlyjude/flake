{
  # `sandboxed package flags`: --allow is read and write, --read is read only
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
        package: flags:
        pkgs.writeShellApplication {
          name = package.meta.mainProgram;

          runtimeInputs = [
            pkgs.nono
            pkgs.python3
            pkgs.uv
          ];

          runtimeEnv.NONO_NO_UPDATE_CHECK = true;

          text = ''
            exec nono run --silent \
              --allow ~/Projects \
              --allow ~/.t3 \
              --allow ${config.xdg.cacheHome}/nix \
              --allow ${config.xdg.cacheHome}/treefmt \
              --allow ${config.xdg.cacheHome}/uv \
              --allow /tmp \
              --read ~/Downloads \
              --read ~/immich-scripts \
              --read ~/mcsr \
              --read ~/Pictures/Screenshots \
              --read ${config.xdg.configHome}/git \
              --read-file ${osConfig.sops.templates.git-identity.path} \
              --read /etc \
              --read /nix \
              --read /run/current-system \
              --read /sys \
              --read /var/log/journal \
              ${lib.concatStringsSep " " flags} \
              -- ${lib.getExe package} "$@"
          '';
        }
        # home-manager picks its claude plugin layout by version
        // {
          inherit (package) version;
        };

      systemd.user.tmpfiles.rules = [
        "d ${config.xdg.cacheHome}/uv 0755 - - -"
      ];
    };
}
