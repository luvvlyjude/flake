{
  flake.nixosModules.theming = {
    xdg = {
      icons = {
        enable = true;
        fallbackCursorThemes = [ "Adwaita" ];
      };
    };
  };

  flake.homeModules.theming =
    { pkgs, ... }:
    {
      home.pointerCursor = {
        enable = true;
        package = pkgs.adwaita-icon-theme;
        name = "Adwaita";
        size = 36;
      };

      dconf.settings."org/gnome/desktop/interface" = {
        color-scheme = "prefer-dark";
      };
    };
}
