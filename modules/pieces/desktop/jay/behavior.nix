{ self, ... }:
let
  inherit (self.lib.jay)
    createMark
    exec
    moveToOutput
    multi
    showWorkspace
    ;
in
{
  flake.homeModules.jay =
    { lib, pkgs, ... }:
    {
      wayland.windowManager.jay.settings = {
        # Vulkan to make gpu-screen-recorder-ui work
        # DP-2 requires vrr always and cursor-hz 60 for cursor to be smooth on some apps
        # OpenGl for cursor tearing, possibly better input delay for cursor
        # no laggy cursor on any apps, breaks gpu-screen-recorder-ui
        gfx-api = "Vulkan";
        use-hardware-cursor = false;

        auto-reload = true;

        unstable-mouse-follows-focus = true;

        idle.minutes = 0;

        repeat-rate = {
          rate = 50;
          delay = 200;
        };

        # window-management-key = "Super_L";

        focus-follows-mouse = false;

        middle-click-paste = false;

        workspace-display-order = "sorted";

        fallback-output-mode = "focus";

        # on-startup = [
        # 	{ type = "exec"; exec = "gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'"; };
        # 	{ type = "exec"; exec = "gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark'"; };
        # ];

        on-graphics-initialized = [
          # restart services that died with the last session
          (exec {
            shell = "systemctl --user reset-failed swaync swayidle; systemctl --user restart swaync swayidle";
          })
          # jay never stops graphical-session.target, so a systemd foot server outlives logout
          (exec [
            "foot"
            "--server"
          ])
          (multi [
            (exec (lib.getExe pkgs.jay-tray-power))
            (moveToOutput { output.name = "left"; })
          ])
          (exec { shell = "sleep 0.25; discord"; })
          (exec { shell = "sleep 5; spotifast"; })
          (showWorkspace "0")
          (createMark "right-monitor")
          (showWorkspace "1")
          (createMark "left-monitor")
        ];

        drm-devices = [
          {
            # RTX 2070 Super (10de:1e84)
            match = {
              pci-vendor = 4318;
              pci-model = 7812;
            };
            direct-scanout = true; # client -> monitor, inactive while compositing; whenever a software cursor is visible
          }
        ];
      };
    };
}
