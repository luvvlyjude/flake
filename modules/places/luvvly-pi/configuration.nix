{
  flake.nixosModules.luvvlyPiConfiguration =
    {
      config,
      modulesPath,
      ...
    }:
    {
      imports = [ "${modulesPath}/profiles/minimal.nix" ];

      # not the shared ssh piece: that only opens the port on tailscale
      services.openssh.enable = true;

      security.sudo.wheelNeedsPassword = false;

      nix.settings.trusted-users = [ config.luvvly.username ];

      zramSwap.enable = true;
    };
}
