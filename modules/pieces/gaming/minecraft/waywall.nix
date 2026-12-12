{ inputs, ... }:
{
  # pam-limits.nix next to this lets waywall request priority scheduling
  flake.nixosModules.waywall =
    { config, ... }:
    {
      users.users.${config.luvvly.username}.extraGroups = [ "input" ];
    };

  flake.homeModules.waywall =
    { config, pkgs, ... }:
    {
      imports = [ inputs.mcsr-nixos.homeManagerModules.waywall ];

      # programs.waywall = {
      #   enable = true;
      #   config = {
      #     # TODO: check out waywork, it looks rly good for config
      #     # enableWaywork = true;
      #     # TODO: use this stuff instead of home-manager linking
      #     # files = {
      #     # };
      #     # programs {
      #     # };
      #   };
      # };

      home.packages = [
        config.nixcraft.client.shared.waywall.package
        # summary of the last run's stats.patch lines, per mode
        (pkgs.writeShellScriptBin "waywall-stats" ''
          exec ${pkgs.gawk}/bin/awk -f ${./waywall-patches/stats.awk} "''${1:-$HOME/.local/state/waywall/wrap-0}"
        '')
      ];

      home.file = {
        # settled: pinned flake input
        # ".config/waywall".source = inputs.waywall-config;

        # tuning: live-editable clone
        ".config/waywall".source =
          config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Projects/waywall-config";
      };
    };
}
