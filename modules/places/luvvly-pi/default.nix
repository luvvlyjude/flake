{ self, ... }:
{
  luvvly.places.luvvly-pi = {
    username = "jude";
    stateVersion = "26.11";
    system = "armv7l-linux";

    nixosModules = [
      self.nixosModules.luvvlyPiConfiguration
      self.nixosModules.luvvlyPiHardware
      self.nixosModules.core
      self.nixosModules.impermanence
      self.nixosModules.piLeds
      self.nixosModules.zram
    ];
  };
}
