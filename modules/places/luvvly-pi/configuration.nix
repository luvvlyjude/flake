{
  flake.nixosModules.luvvlyPiConfiguration =
    {
      config,
      modulesPath,
      ...
    }:
    {
      imports = [ "${modulesPath}/profiles/minimal.nix" ];

      services = {
        # not the shared ssh piece: that only opens the port on tailscale
        openssh.enable = true;

        journald.settings.Journal.SystemMaxUse = "50M";
        lvm.enable = false;
        userborn = {
          enable = true;
          # Keep allocated IDs across boots with a tmpfs root.
          passwordFilesLocation = "/var/lib/nixos";
        };
      };

      security.sudo.wheelNeedsPassword = false;

      nix = {
        # not the shared nh piece: nh can't be cross-compiled for armv7l right now
        gc = {
          automatic = true;
          options = "--delete-older-than 30d";
        };

        settings.trusted-users = [ config.luvvly.username ];
      };

      nixpkgs.flake = {
        setNixPath = false;
        setFlakeRegistry = false;
      };

      boot = {
        bcache.enable = false;

        tmp.useTmpfs = true;
      };

      fonts.fontconfig.enable = false;
      system = {
        disableInstallerTools = true;
        etc.overlay.enable = true;
        nixos-init.enable = true;
      };
    };
}
