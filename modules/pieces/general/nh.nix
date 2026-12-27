{
  flake.nixosModules.nh = { config, ... }: {
    programs.nh = {
      enable = true;

      flake = "${config.users.users.${config.luvvly.username}.home}/Projects/flake";

      clean = {
        enable = true;
        extraArgs = "--keep 5 --keep-since 7d";
      };
    };
  };
}
