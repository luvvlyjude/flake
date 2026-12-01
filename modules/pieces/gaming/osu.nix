{
  flake.nixosModules.osu.hardware.opentabletdriver = {
    enable = true;
    daemon.enable = false;
  };

  flake.homeModules.osu =
    { pkgs, ... }:
    {
      home.packages = [
        (pkgs.osu-lazer-bin.override {
          nativeWayland = true;
        })
      ];
    };
}
