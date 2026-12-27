{
  flake.nixosModules.users = { config, lib, ... }: {
    options.luvvly.username = lib.mkOption { type = lib.types.str; };

    config = {
      services.openssh.settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
      };

      users = {
        mutableUsers = false;

        users = {
          root.hashedPassword = "!";

          ${config.luvvly.username} = {
            isNormalUser = true;
            uid = 1000;

            extraGroups = [
              "wheel"
            ];

            openssh.authorizedKeys.keys = [
              "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAmea0rVQLhyQQ+5MDkrTsJ0gmEvEsc0+vlHdG+M7F9E jude@luvvly-laptop"
              "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIA1vBB7gtJoV+JsXwSD1/fkTOKsKNv7/TscAn5k7zExU jude@luvvly-pc"
            ];
          };
        };
      };
    };
  };
}
