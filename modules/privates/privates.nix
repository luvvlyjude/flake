{ inputs, ... }:
let
  # luvvly-pc host age key: decrypts on switch and used by sops for edits
  luvvly-pc = "age1tgue6pmlg4j69h6kju5xkmjac4twpfkrfvxkwlkarrkz9hg5nd0q38rrwm";
in
{
  flake.nixosModules.privates = { config, pkgs, ... }: {
    imports = [ inputs.sops-nix.nixosModules.sops ];

    sops = {
      defaultSopsFile = ./privates.yaml;

      age = {
        keyFile = "/var/lib/sops/age/keys.txt";
        generateKey = true;
        sshKeyPaths = [ ];
      };
      gnupg.sshKeyPaths = [ ];

      secrets."passwords/${config.luvvly.username}".neededForUsers = true;
    };

    users.users.${config.luvvly.username}.hashedPasswordFile =
      config.sops.secrets."passwords/${config.luvvly.username}".path;

    environment = {
      systemPackages = [
        pkgs.age
        pkgs.sops
      ];

      sessionVariables = {
        SOPS_AGE_KEY_FILE = "/var/lib/sops/age/keys.txt";
        SOPS_CONFIG = "/etc/sops/config.yaml";
      };

      # fixed path so open shells pick up rule changes after a rebuild
      etc."sops/config.yaml".source = (pkgs.formats.yaml_1_2 { }).generate "sops.yaml" {
        creation_rules = [
          {
            path_regex = "privates\\.yaml$";
            key_groups = [
              {
                age = [
                  luvvly-pc
                ];
              }
            ];
          }
        ];
      };
    };
  };
}
