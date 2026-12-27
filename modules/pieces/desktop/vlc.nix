{
  flake.homeModules.vlc = { pkgs, ... }: {
    home.packages = [ pkgs.vlc ];

    xdg.mimeApps.defaultApplications = {
      "audio/aac" = "vlc.desktop";
      "audio/flac" = "vlc.desktop";
      "audio/mpeg" = "vlc.desktop";
      "audio/vnd.wave" = "vlc.desktop";

      "video/matroska" = "vlc.desktop";
      "video/mp4" = "vlc.desktop";
      "video/vnd.avi" = "vlc.desktop";
    };
  };
}
