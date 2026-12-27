{ self, ... }:
let
  inherit (self.lib.jay) exec;
in
{
  flake.homeModules.jay =
    { lib, pkgs, ... }:
    {
      wayland.windowManager.jay.settings = {
        # sharp on the 4k monitor, but xwayland games render at 4k
        xwayland.scaling-mode = "downscaled";

        on-graphics-initialized = [
          # app size, fallback cursor, main monitor for steam notifications
          (exec { shell = "echo 'Xft.dpi: 192' | ${lib.getExe pkgs.xrdb} -nocpp -merge"; })
          (exec {
            shell = "${lib.getExe pkgs.xsetroot} -xcf ${pkgs.adwaita-icon-theme}/share/icons/Adwaita/cursors/left_ptr 72";
          })
          (exec { shell = "${lib.getExe pkgs.xrandr} --fb 7680x4320 --output DP-2 --primary"; })
        ];
      };
    };
}
