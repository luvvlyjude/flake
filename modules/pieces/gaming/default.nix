{ self, ... }:
{
  flake.nixosModules.gaming = {
    imports = [
      self.nixosModules.gamemode
      self.nixosModules.steam
    ];
  };

  flake.homeModules.gaming = {
    imports = [
      self.homeModules.mangohud
    ];
  };
}
