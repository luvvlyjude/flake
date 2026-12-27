{
  flake.nixosModules.steam = { pkgs, ... }: {
    # lets proton use the kernel's windows thread sync
    boot.kernelModules = [ "ntsync" ];

    programs.steam = {
      enable = true;

      # xwayland runs at 2x, so double the normal 36
      package = pkgs.steam.override { extraEnv.XCURSOR_SIZE = 72; };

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
