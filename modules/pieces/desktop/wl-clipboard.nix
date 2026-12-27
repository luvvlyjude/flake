{
  flake.homeModules.wl-clipboard = { pkgs, ... }: {
    home.packages = [
      pkgs.wl-clipboard
    ];
  };
}
