{
  config,
  inputs,
  lib,
  self,
  withSystem,
  ...
}:
let
  inherit (lib) mkOption types;
  systems = import ../../systems/systems.nix;
in
{
  options.luvvly.places = mkOption {
    type = types.attrsOf (
      types.submodule {
        options = {
          username = mkOption { type = types.str; };
          stateVersion = mkOption { type = types.str; };
          system = mkOption { type = types.str; };
          nixosModules = mkOption { type = types.listOf types.deferredModule; };
          homeModules = mkOption { type = types.listOf types.deferredModule; };
        };
      }
    );
  };

  config = {
    flake.nixosConfigurations = lib.mapAttrs (
      hostName: host:
      let
        entry = systems.${host.system};
      in
      withSystem host.system (
        { pkgs, ... }:
        inputs.${entry.nixpkgs}.lib.nixosSystem {
          modules = [
            inputs.${entry.nixpkgs}.nixosModules.readOnlyPkgs

            {
              nixpkgs.pkgs = pkgs;
              luvvly.username = host.username;
              networking.hostName = hostName;
              system.stateVersion = host.stateVersion;
            }

            # import nixosModules list
            { imports = host.nixosModules; }
          ]
          ++ lib.optionals (host.homeModules != [ ]) [
            self.nixosModules.home-manager
            { home-manager.users.${host.username}.imports = host.homeModules; }
          ];
        }
      )
    ) config.luvvly.places;
  };
}
