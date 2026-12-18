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

      # fetch legal mods by modid for a minecraft version
      mkMcsrMods =
        let
          inherit (lib.importJSON "${inputs.mcsr-meta}/mods.json") mods;
        in
        version:
        map (
          name:
          let
            mod = lib.findFirst (m: m.modid == name) (throw "mcsr-meta: no mod ${name}") mods;
            file = lib.findFirst (
              v: lib.elem version v.target_version
            ) (throw "mcsr-meta: ${name} has no ${version}") mod.versions;
          in
          pkgs.fetchurl { inherit (file) url sha512; }
        );
    in
    {
      imports = [
        inputs.nixcraft.homeModules.default
      ];

      # keep mcsr ranked input from gc because download count updates the hash
      home.extraDependencies = [ inputs.mcsr-ranked ];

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

            mods = mkMcsrMods "1.16.1" [
              "antigone"
              "antiresourcereload"
              "atum"
              "chunkumulator"
              "extra-options"
              "fast_reset"
              "forceport"
              "hermes"
              "hermes-core"
              "krypton"
              "lazydfu"
              "lazystronghold"
              "lithium"
              "sodium"
              "speedrunapi"
              "speedrunigt"
              "standardsettings"
              "starlight"
              "state-output"
              "voyager"
              "worldpreview"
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
              mods = mkMcsrMods "1.16.1" [
                "glacier"
                "seedqueue"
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
