{ inputs, ... }:
{
  # while ktrompfl's flake has outputs, including it as an input brings in many other inputs
  flake.overlays.ninjabrain-box = final: _prev: {
    ninjabrain-box = final.callPackage "${inputs.ktrompfl}/pkgs/ninjabrain-box" {
      inherit inputs;
      pkgs = final;
    };
  };

  flake.homeModules.ninjabrainBot =
    {
      lib,
      pkgs,
      ...
    }:
    let
      prefsXml = pkgs.writeText "prefs.xml" ''
        <?xml version="1.0" encoding="UTF-8" standalone="no"?>
        <!DOCTYPE map SYSTEM "http://java.sun.com/dtd/preferences.dtd">
        <map MAP_XML_VERSION="1.0">
          <entry key="angle_adjustment_display_type" value="1"/>
          <entry key="angle_adjustment_type" value="1"/>
          <entry key="default_boat_type" value="2"/>
          <entry key="direction_help_enabled" value="true"/>
          <entry key="hotkey_decrement_code" value="65542"/>
          <entry key="hotkey_decrement_modifier" value="0"/>
          <entry key="hotkey_increment_code" value="65543"/>
          <entry key="hotkey_increment_modifier" value="0"/>
          <entry key="hotkey_redo_code" value="65602"/>
          <entry key="hotkey_redo_modifier" value="0"/>
          <entry key="hotkey_reset_code" value="65600"/>
          <entry key="hotkey_reset_modifier" value="0"/>
          <entry key="hotkey_undo_code" value="65601"/>
          <entry key="hotkey_undo_modifier" value="0"/>
          <entry key="language_v2" value="en-US"/>
          <entry key="mismeasure_warning_enabled" value="true"/>
          <entry key="sensitivity" value="0.02291165"/>
          <entry key="sensitivity_manual" value="0.02291165"/>
          <entry key="settings_version" value="3"/>
          <entry key="show_angle_updates" value="true"/>
          <entry key="sigma_boat" value="7.0E-4"/>
          <entry key="size" value="0"/>
          <entry key="stronghold_display_type" value="2"/>
          <entry key="translucent" value="false"/>
          <entry key="use_precise_angle" value="true"/>
          <entry key="view" value="1"/>
        </map>
      '';
    in
    {
      home.packages = [
        (pkgs.ninjabrain-bot.override { jre = pkgs.temurin-bin-17; })
        pkgs.ninjabrain-box
      ];

      # java ignores Xft.dpi and needs libxcursor for themed cursors
      # only the launcher, waywall runs its own xwayland
      xdg.desktopEntries.ninjabrain-bot = {
        name = "Ninjabrain Bot";
        exec = "env LD_LIBRARY_PATH=${
          lib.makeLibraryPath [ pkgs.libxcursor ]
        } GDK_SCALE=2 XCURSOR_SIZE=72 ninjabrain-bot";
        icon = "ninjabrain-bot";
        categories = [ "Game" ];
      };

      # home.file = {
      #   ".config/ninjabrain-box/config.toml" = {
      #     text = pkgs.writers.writeTOML "ninjabrain-box.toml" {
      #       bot.settings = {
      #                # green boat
      #                mc-version = "pre-1.19";
      #                sensitivity = 0.02291165;
      #                sigma-boat = 0.0007;
      #              };
      #
      #              window = {
      #                output = "HDMI-A-1";
      #                anchor = [
      #                  "top"
      #                  "right"
      #                ];
      #                coordinates = "chunk";
      #                predictions = 3;
      #                # font = "${config.theme.fonts.monospace.package}/share/fonts/truetype/NerdFonts/JetBrainsMono/JetBrainsMonoNerdFontMono-Regular.ttf";
      #                # font-size = 17.0;
      #                opacity = 0.85;
      #              };
      #
      #              behavior = {
      #                start-hidden = false;
      #                only-when-focused = [ "waywall" ]; # `show` overrides it until refocus
      #                start-with-throws = false;
      #                mode = "unbound"; # restricted
      #              };
      #
      #              palette = lib.genAttrs (map (digit: "base0${digit}") (lib.stringToCharacters "0123456789ABCDEF")) (
      #                name: config.theme.colors.withHashtag.${name}
      #              );
      #            };
      #   };
      # };

      home.activation.ninjabrainbotPrefs = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        run install -Dm644 ${prefsXml} "$HOME/.java/.userPrefs/ninjabrainbot/prefs.xml"
      '';
    };
}
