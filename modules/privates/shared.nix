{
  # Keep copies readable in running nono sessions when sops rotates /run/secrets.
  # add `restartUnits = [ "systemd-tmpfiles-resetup.service" ]` to the secret so edits show up
  flake.nixosModules.privates =
    { config, lib, ... }:
    {
      options.luvvly.sharedSecrets = lib.mkOption {
        type = lib.types.attrsOf lib.types.str;
        default = { };
      };

      config.systemd.tmpfiles.settings.shared-secrets = {
        "/run/shared-secrets".d.mode = "0755";
      }
      // lib.mapAttrs' (
        name: path:
        lib.nameValuePair "/run/shared-secrets/${name}" {
          r = { };
          C = {
            argument = path;
            mode = "0400";
            user = config.luvvly.username;
          };
        }
      ) config.luvvly.sharedSecrets;
    };
}
