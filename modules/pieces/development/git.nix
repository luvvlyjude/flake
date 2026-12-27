{ self, ... }:
{
  flake.nixosModules.git =
    { config, ... }:
    {
      programs.git = {
        enable = true;
      };

      sops = {
        secrets."emails/online" = { };

        templates.git-identity = {
          content = ''
            [user]
              email = ${config.sops.placeholder."emails/online"}
          '';
          owner = config.luvvly.username;
          restartUnits = [ "systemd-tmpfiles-resetup.service" ];
        };
      };

      luvvly.sharedSecrets.git-identity = config.sops.templates.git-identity.path;

      # home half needs the shared secret above, so it comes with this module
      home-manager.sharedModules = [ self.homeModules.git ];
    };

  flake.homeModules.git = {
    programs.git = {
      enable = true;

      includes = [ { path = "/run/shared-secrets/git-identity"; } ];

      settings = {
        init = {
          defaultBranch = "main";
        };

        url = {
          "git@github.com:".pushInsteadOf = "https://github.com/";
        };

        user.name = "jude";
      };

      ignores = [
        "**/.claude/*"
      ];

      signing = {
        format = "ssh";
        key = "~/.ssh/id_ed25519.pub";
        signByDefault = true;
      };
    };
  };
}
