{
  config,
  inputs,
  lib,
  self,
  ...
}:
let
  systems = import ../systems/systems.nix;
in
{
  imports = [
    inputs.treefmt-nix.flakeModule
  ];

  systems = import inputs.systems;

  perSystem =
    { pkgs, system, ... }:
    {
      # used to set nixpkgs.pkgs in hosts using withSystem
      # this is the flake-wide declaration of what pkgs is
      _module.args.pkgs =
        let
          entry = systems.${system};
        in
        # null when native: nixpkgs reuses these args for pkgsi686Linux, and a set crossSystem breaks it
        import inputs.${entry.nixpkgs} {
          localSystem = entry.buildSystem;
          crossSystem = if entry.buildSystem == system then null else system;
          config = {
            allowUnfree = true;
          }
          // entry.config;
          # every overlay this flake has applied globally
          overlays = lib.attrValues config.flake.overlays;
        };

      checks = {
        statix = pkgs.runCommandLocal "check-statix" { } ''
          ${lib.getExe pkgs.buildPackages.statix} check ${self}
          touch $out
        '';

        deadnix = pkgs.runCommandLocal "check-deadnix" { } ''
          ${lib.getExe pkgs.buildPackages.deadnix} --fail ${self}
          touch $out
        '';
      };

      treefmt.programs = {
        deadnix.enable = true;
        nixfmt.enable = true;
        statix.enable = true;
      };
    };
}
