{ self, ... }:
{
  flake.nixosModules.mcp =
    { config, ... }:
    {
      sops.secrets."context7/api-key".restartUnits = [ "systemd-tmpfiles-resetup.service" ];
      luvvly.sharedSecrets.context7-api-key = config.sops.secrets."context7/api-key".path;

      # home half needs the shared secret above, so it comes with this module
      home-manager.sharedModules = [ self.homeModules.mcp ];
    };

  flake.homeModules.mcp =
    {
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib) getExe;
    in
    {
      # enabled per agent with `enableMcpIntegration`
      programs.mcp = {
        enable = true;

        servers = {
          context7 = {
            command = getExe pkgs.context7-mcp;
            env.CONTEXT7_API_KEY.file = "/run/shared-secrets/context7-api-key";
          };

          nixos.command = getExe pkgs.mcp-nixos;
        };
      };
    };
}
