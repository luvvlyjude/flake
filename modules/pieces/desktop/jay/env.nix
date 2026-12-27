{
  flake.homeModules.jay.wayland.windowManager.jay.settings = {
    env = {
      GDK_BACKEND = "wayland";
      QT_QPA_PLATFORM = "wayland";
      SDL_VIDEODRIVER = "wayland";
      CLUTTER_BACKEND = "wayland";
      XDG_SESSION_TYPE = "wayland";

      __GLX_VENDOR_LIBRARY_NAME = "nvidia";
      LIBVA_DRIVER_NAME = "nvidia";

      RANGER_LOAD_DEFAULT_RC = "FALSE";
    };
  };
}
