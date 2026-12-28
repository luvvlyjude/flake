{
  flake.nixosModules.steam = { pkgs, ... }: {
    # faster windows thread sync in proton
    boot.kernelModules = [ "ntsync" ];

    programs.steam = {
      enable = true;

      package = pkgs.steam.override {
        # skip "processing vulkan shaders", steam breaks big nvidia caches (steam-for-linux#13622)
        extraArgs = "+bShaderAllowReplayOnNVIDIA 0";

        extraEnv = {
          # double the normal 36, xwayland runs at 2x
          XCURSOR_SIZE = 72;

          # keep shader workers running despite jay's fake io wait
          FOSSILIZE_DISABLE_RATE_LIMITER = 1;
        };
      };

      extraCompatPackages = [ pkgs.proton-ge-bin ];

      extraPackages = [
        # launch options: game-wayland %command%
        (pkgs.writeShellScriptBin "game-wayland" ''
          export PROTON_ENABLE_WAYLAND=1
          export XCURSOR_SIZE=36

          # give each game its own 16 GiB shader cache, away from steam's broken one
          cache="$HOME/.cache/nvidia-steam/$SteamAppId"
          mkdir -p "$cache"
          export __GL_SHADER_DISK_CACHE_PATH="$cache"
          export __GL_SHADER_DISK_CACHE_SIZE=$((16 * 1024 ** 3))
          export __GL_SHADER_DISK_CACHE_SKIP_CLEANUP=1

          exec gamemoderun "$@"
        '')
      ];
    };
  };
}
