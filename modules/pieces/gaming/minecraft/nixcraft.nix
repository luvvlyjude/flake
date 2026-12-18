{ inputs, ... }:
{
  flake.homeModules.nixcraft =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      screenshotsDir = "${config.home.homeDirectory}/Pictures/Screenshots/Minecraft";

      # get a mod file from a name and version range
      # fetch external mod file if the file is .json
      mkLegalMod =
        name: versionRange:
        let
          dir = "${inputs.legal-mods}/legal-mods/${name}/${versionRange}";
          file = "${dir}/${builtins.head (builtins.attrNames (builtins.readDir dir))}";
          json = builtins.fromJSON (builtins.readFile file);
        in
        if lib.hasSuffix ".json" file then
          pkgs.fetchurl {
            url = json.link;
            sha512 = json.hash;
          }
        else
          file;
    in
    {
      imports = [
        inputs.nixcraft.homeModules.default
      ];

      systemd.user.tmpfiles.rules = [ "d ${screenshotsDir} 0755 - - -" ];

      nixcraft = {
        enable = true;

        client = {
          shared = {
            binEntry.enable = true;
            desktopEntry.enable = true;
            fabricLoader.enable = true;
            waywall = {
              enable = true;
              # Direct scanout with tearing, and no mirror flicker on NVIDIA; in order, each needs the
              # ones before it. 0017 is test-only (stats for `waywall-stats`).
              package = pkgs.waywall.overrideAttrs (old: {
                patches = (old.patches or [ ]) ++ [
                  ./waywall-patches/0001-opaque-region.patch
                  ./waywall-patches/0002-unmap-overlay.patch
                  ./waywall-patches/0003-skip-unchanged-layout.patch
                  ./waywall-patches/0004-mirror-explicit-sync.patch
                  ./waywall-patches/0005-dmabuf-cache.patch
                  ./waywall-patches/0006-mirror-throttle.patch
                  ./waywall-patches/0007-overlay-damage.patch
                  ./waywall-patches/0008-release-gating.patch
                  ./waywall-patches/0009-inplace-draw.patch
                  ./waywall-patches/0010-inplace-floating.patch
                  ./waywall-patches/0011-inplace-cursor.patch
                  ./waywall-patches/0012-cursor-scale.patch
                  ./waywall-patches/0013-host-refresh.patch
                  ./waywall-patches/0014-cursor-handoff.patch
                  ./waywall-patches/0015-cursor-position.patch
                  ./waywall-patches/0016-mirror-resize.patch
                  ./waywall-patches/0017-stats.patch
                ];
                # 0011 loads the cursor image with libXcursor
                buildInputs = old.buildInputs ++ [
                  pkgs.libx11
                  pkgs.libxcursor
                  pkgs.xorgproto
                ];
              });
            };
            useDiscreteGPU = true;

            account = {
              username = "luvvlyjude";
              uuid = "c4c1f710-f754-4223-848d-91d2f1725c51";
              offline = false;
            };

            enableMangoHud = true;
            envVars.MANGOHUD_CONFIG = "fps_limit=300,no_display";
            jemalloc.enable = true;

            runtimePrograms = [
              pkgs.jay
              pkgs.jq
              pkgs.procps
              pkgs.ydotool
              pkgs.ninjabrain-bot
            ];

            launchPrefix.gamemode = {
              command = [ "${pkgs.gamemode}/bin/gamemoderun" ];
              priority = 700;
              separator = null;
            };

            optionsTxt = {
              skipMultiplayerWarning = true;
              syncChunkWrites = false;
              tutorialStep = "none";
            };

            java = {
              package = inputs.mcsr-nixos.packages.${pkgs.stdenv.hostPlatform.system}.graalvm-21;
              D."org.lwjgl.glfw.libname" = lib.mkForce "${pkgs.glfw-mcsr}/lib/libglfw.so";
              minMemory = 4096;
              maxMemory = 4096;
              extraArguments = [
                "-XX:+UseZGC"
                "-XX:+AlwaysPreTouch"
                "-Dgraal.TuneInlinerExploration=1"
                "-XX:NmethodSweepActivity=1"
              ];
            };

            files = {
              "screenshots".source = config.lib.file.mkOutOfStoreSymlink screenshotsDir;
            }
            //
              lib.mapAttrs
                (_: source: {
                  inherit source;
                  method = "copy";
                })
                {
                  "config/mcsr/extra-options.json" = ./mc-config-files/extra-options.json;
                  "config/mcsr/sodium.json" = ./mc-config-files/sodium.json;
                  "config/mcsr/standardsettings.json" = ./mc-config-files/standardsettings.json;
                  "config/mcsr/worldpreview.json" = ./mc-config-files/worldpreview.json;
                  "hotbar.nbt" =
                    pkgs.runCommand "hotbar.nbt" { nativeBuildInputs = [ pkgs.python3Packages.nbtlib ]; }
                      ''
                        nbt -w "$(< ${./mc-config-files/hotbar.snbt})" --plain $out
                      '';
                };

            mods = [
              (mkLegalMod "antigone" "1.16.1")
              (mkLegalMod "antiresourcereload" "1.16.1")
              (mkLegalMod "atum" "1.16-1.16.1")
              (mkLegalMod "chunkumulator" "1.16-1.16.1")
              (mkLegalMod "extra-options" "1.16-1.16.1")
              (mkLegalMod "fast_reset" "1.16-1.16.5")
              (mkLegalMod "forceport" "1.14-1.21.8")
              (mkLegalMod "hermes" "1.16.1")
              (mkLegalMod "hermes-core" "1.0+")
              (mkLegalMod "krypton" "1.15-1.16.1")
              (mkLegalMod "lazydfu" "1.14-1.18.2")
              (mkLegalMod "lazystronghold" "1.16.1")
              (mkLegalMod "lithium" "1.16.1")
              (mkLegalMod "sodium" "1.16.1")
              (mkLegalMod "speedrunapi" "1.16-1.16.1")
              (mkLegalMod "speedrunigt" "1.16.1")
              (mkLegalMod "standardsettings" "1.16-1.16.1")
              (mkLegalMod "starlight" "1.16-1.16.5")
              (mkLegalMod "state-output" "1.16-1.18.1")
              (mkLegalMod "voyager" "1.14-1.16.5")
              (mkLegalMod "worldpreview" "1.16-1.16.1")
            ];
          };

          instances = {
            seedqueue = {
              version = "1.16.1";
              waywall.profile = "seedqueue";
              files."config/mcsr/seedqueue.json" = {
                source = ./mc-config-files/seedqueue.json;
                method = "copy";
              };
              java = {
                minMemory = 10240;
                maxMemory = 12288;
              };
              mods = [
                (mkLegalMod "glacier" "1.16.1")
                (mkLegalMod "seedqueue" "1.16.1")
              ];
            };

            ranked = {
              version = "1.16.1";
              waywall.profile = "ranked";
              mods =
                let
                  jar = builtins.head (builtins.head (lib.importJSON inputs.mcsr-ranked)).files;
                in
                [
                  (pkgs.fetchurl {
                    inherit (jar) url;
                    inherit (jar.hashes) sha512;
                  })
                ];
            };
          };
        };
      };
    };
}
