{
  flake.nixosModules.steam = { pkgs, ... }: {
    # lets proton use the kernel's windows thread sync
    boot.kernelModules = [ "ntsync" ];

    programs.steam = {
      enable = true;

      package = pkgs.steam.override {
        extraEnv = {
          # xwayland runs at 2x, so double the normal 36
          XCURSOR_SIZE = 72;

          # stop steam pausing shader workers over jay's fake io wait
          FOSSILIZE_DISABLE_RATE_LIMITER = 1;
        };
      };

      extraCompatPackages = [ pkgs.proton-ge-bin ];

      extraPackages = [
        # launch options: game-wayland %command%
        (pkgs.writeShellScriptBin "game-wayland" ''
          export PROTON_ENABLE_WAYLAND=1
          export XCURSOR_SIZE=36
          exec gamemoderun "$@"
        '')
      ];
    };
  };
}
