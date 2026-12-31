{
  # TODO: drop once greshake/i3status-rust#2365 is in nixpkgs
  flake.overlays.i3status-rust = final: prev: {
    i3status-rust = prev.i3status-rust.overrideAttrs (old: {
      src = final.fetchFromGitHub {
        owner = "luvvlyjude";
        repo = "i3status-rust";
        rev = "3c7076a7f4e6c8890f988afe7019458453dd5eb5";
        hash = "sha256-fRlL56+2ZuMhe5U6eAf+eOyevmKWaZew/NtJH0E5ltc=";
      };
      cargoHash = "sha256-F2kuD4kDd1KnaJ6uXOZDvg2QOYtz2LXP5SQfRLcZRnc=";
      buildInputs = old.buildInputs ++ [ final.aws-lc ];
      # finds libnvidia-ml
      postFixup = "patchelf --add-rpath /run/opengl-driver/lib $out/bin/i3status-rs\n" + old.postFixup;
    });
  };

  flake.homeModules.i3statusRust =
    {
      lib,
      pkgs,
      ...
    }:

    let
      # nix has no \u escape, so let JSON decode it
      glyph = code: builtins.fromJSON ''"\u${code}"'';

      gib = "w:3, p:Gi, hide_unit, pad_with:''";
      mbit = "w:2, prefix:M, unit:b";

      # mouse battery, read every minute or on replug
      mouse = pkgs.writers.writePython3Bin "mouse" { } ''
        import json
        import time
        from pathlib import Path

        DRIVER = Path("/sys/bus/hid/drivers/razermouse")


        def read(path):
            try:
                return int(path.read_text())
            except (OSError, ValueError):
                return 0


        start = time.monotonic()
        previous = None
        while True:
            # prefer the cable (007C) over the dongle (007D)
            device = min(DRIVER.glob("*/charge_level"), default=None)
            now = time.monotonic()

            if device != previous:
                previous = device
                changed = now
                due = now
                if device is None:
                    # hide the block
                    print(json.dumps({"text": ""}), flush=True)

            if device is not None and now >= due:
                level = read(device)
                # 0 means asleep
                due = now + (0 if not level and now - changed < 15 else 60)
                if level:
                    charging = read(device.with_name("charge_status"))
                    status = {
                        "icon": "mouse_charging" if charging else "mouse",
                        "state": "Good" if charging else "Idle",
                        "text": f"{level * 100 // 255}%",
                    }
                    print(json.dumps(status), flush=True)

            # stay in step with the rest of the bar
            time.sleep(5 - (time.monotonic() - start) % 5)
      '';
    in
    {
      programs.i3status-rust = {
        enable = true;

        bars = {
          jay = {
            settings = {
              theme = {
                theme = "plain";
                overrides = {
                  idle_fg = "#ffffff";
                  separator = "  ";
                  start_separator = "";
                };
              };
              icons = {
                icons = "awesome6";
                overrides = {
                  cpu = glyph "f2db"; # microchip
                  disk_drive = glyph "f1c0"; # database
                  gpu = glyph "f11b"; # gamepad
                  memory_mem = glyph "f538"; # memory
                  mouse = glyph "f8cc"; # computer-mouse
                  mouse_charging = glyph "f0e7"; # bolt
                };
              };
            };
            blocks = [
              {
                block = "cpu";
                format = "$icon$utilization";
              }
              {
                block = "nvidia_gpu";
                format = lib.concatStrings [
                  "$icon$utilization "
                  "($vram_used.eng(${gib})/"
                  "$vram_total.eng(${gib}))"
                ];
                # temps
                idle = 60;
                good = 75;
                info = 85;
                warning = 90;
              }
              {
                block = "memory";
                format = lib.concatStrings [
                  "$icon"
                  "$mem_used.eng(${gib})/"
                  "$mem_total.eng(${gib})"
                  # range hides values below 100 MiB, which would round to 0.0
                  "{ ($zswap_compressed.eng(${gib}, range:100Mi..))|}"
                ];
              }
              {
                block = "memory";
                format = lib.concatStrings [
                  "$icon_swap"
                  "$swap_used.eng(${gib}, range:100Mi..)/"
                  "$swap_total.eng(${gib}) "
                  "($zswap_decompressed.eng(${gib})) |"
                ];
              }
              {
                block = "disk_space";
                format = lib.concatStrings [
                  "$icon"
                  "$used.eng(${gib})/"
                  "$total.eng(${gib})"
                ];
              }
              {
                block = "net";
                format = lib.concatStrings [
                  "$icon{$signal_strength | }"
                  "^icon_net_down$speed_down.eng(${mbit}) "
                  "^icon_net_up$speed_up.eng(${mbit})"
                ];
                interval = 3;
              }
              {
                block = "backlight";
                format = "$icon$brightness";
                # TODO: i kinda want a monitor emoji when missing
                # missing_format = "\\uf108";
                missing_format = "";
              }
              {
                block = "custom";
                command = lib.getExe mouse;
                format = "$icon$text";
                hide_when_empty = true;
                json = true;
                persistent = true;
              }
              {
                block = "sound";
                format = "$icon$volume";
                show_volume_when_muted = true;
                headphones_indicator = true;
              }
              {
                block = "battery";
                format = "$icon$percentage";
                full_format = "$icon$percentage";
                missing_format = "";
              }
              {
                block = "time";
                format = "$icon $timestamp.datetime(f:'%A %B %-e %R')";
              }
            ];
          };
        };
      };
    };
}
