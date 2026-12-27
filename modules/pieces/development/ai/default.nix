{ inputs, self, ... }:
{
  flake.homeModules.ai =
    { pkgs, ... }:
    {
      imports = [
        self.homeModules.claude
        self.homeModules.codex
        self.homeModules.nono
        self.homeModules.rules
      ];

      home.packages = [
        inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.ccusage
        pkgs.ripgrep
      ];
    };
}
