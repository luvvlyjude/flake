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
              # Direct scanout with tearing, and no mirror flicker on NVIDIA; each patch needs the ones above it
              package = pkgs.waywall.overrideAttrs (old: {
                patches = (old.patches or [ ]) ++ [
                  ./waywall-patches/0001-gl-glFinish-before-swapping-to-stop-mirror-flicker.patch
                  ./waywall-patches/0002-surface-forward-opaque-region-to-the-host-compositor.patch
                  ./waywall-patches/0003-scene-unmap-the-overlay-surface-while-idle.patch
                  ./waywall-patches/0004-gl-sync-mirror-reads-with-the-game-s-buffers.patch
                  ./waywall-patches/0005-gl-hand-the-host-a-fence-instead-of-glFinish.patch
                  ./waywall-patches/0006-scene-draw-into-the-game-buffer-when-it-fills-the-wi.patch
                  ./waywall-patches/0007-scene-composite-the-whole-frame-when-the-game-is-sma.patch
                  ./waywall-patches/0008-scene-draw-floating-views-itself.patch
                  ./waywall-patches/0009-scene-draw-the-cursor-itself.patch
                  ./waywall-patches/0010-perf-skip-idle-GL-work-and-unneeded-fence-exports.patch
                  ./waywall-patches/0011-cursor-load-the-Xcursor-theme-at-the-host-s-buffer-s.patch
                ];
                # 0009 loads the cursor image with libXcursor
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
              mods = [
                (pkgs.fetchurl {
                  url = "https://cdn.modrinth.com/data/I9W1u5Ac/versions/Uppa2nGO/mcsrranked-6.0.12.jar";
                  hash = "sha256-88U8h4jTG7hlugNPoKIawHWB07365RsevulblCatrE0=";
                })
              ];
            };
          };
        };
      };
    };
}
