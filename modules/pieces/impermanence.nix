{ inputs, ... }:
{
  flake.nixosModules.impermanence = {
    imports = [ inputs.preservation.nixosModules.default ];

    preservation = {
      enable = true;

      preserveAt."/persist" = {
        files = [
          {
            file = "/etc/machine-id";
            inInitrd = true;
          }
        ];

        directories = [
          {
            directory = "/var/lib/nixos";
            inInitrd = true;
          }
          "/var/lib/systemd"
          "/var/log"
        ];
      };
    };

    services.openssh.hostKeys = [
      {
        path = "/persist/etc/ssh/ssh_host_ed25519_key";
        type = "ed25519";
      }
    ];

    systemd.suppressedSystemUnits = [ "systemd-machine-id-commit.service" ];
  };
}
