{ self, ... }:
{
  flake.nixosModules.mcp =
    { config, ... }:
    {
      sops.secrets."context7/api-key".owner = config.luvvly.username;

      # home half needs the sops secret above, so it comes with this module
      home-manager.sharedModules = [ self.homeModules.mcp ];
    };

  flake.homeModules.mcp =
    {
      lib,
      osConfig,
      pkgs,
      ...
    }:
    let
      inherit (lib) getExe;
    in
    {
      # enabled in claude with `enableMcpIntegration`.
      programs.mcp = {
        enable = true;

        servers = {
          context7 = {
            command = getExe pkgs.context7-mcp;
            env.CONTEXT7_API_KEY.file = osConfig.sops.secrets."context7/api-key".path;
          };

          nixos.command = getExe pkgs.mcp-nixos;
        };
      };
    };
}
