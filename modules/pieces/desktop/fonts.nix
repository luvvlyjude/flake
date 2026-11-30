{
  flake.nixosModules.fonts = { pkgs, ... }: {
    fonts = {
      enableDefaultPackages = false;
      packages = with pkgs; [
        noto-fonts
        noto-fonts-cjk-sans
        font-awesome
      ];
    };
  };
}
