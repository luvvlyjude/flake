{
  flake.nixosModules.zswap = {
    boot.zswap = {
      enable = true;
    };

    # swap idle app memory into zswap before dropping file cache
    boot.kernel.sysctl."vm.swappiness" = 100;
  };
}
