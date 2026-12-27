{ self, ... }:
{
  flake.nixosModules.development = {
    imports = [
      self.nixosModules.git
      self.nixosModules.mcp
    ];
  };

  flake.homeModules.development = {
    imports = [
      self.homeModules.ai
      self.homeModules.gh
      self.homeModules.lsp
      self.homeModules.neovim
      self.homeModules.vscodium
      self.homeModules.zed
    ];
  };
}
