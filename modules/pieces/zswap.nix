{
  flake.nixosModules.zswap = {
    boot.zswap = {
      enable = true;
    };

    boot.kernel.sysctl = {
      # swap idle app memory into zswap before dropping file cache
      "vm.swappiness" = 100;
      "vm.page-cluster" = 0;
    };
  };
}
