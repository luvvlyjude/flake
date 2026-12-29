{
  # Status LEDs for the Raspberry Pi 2: green is network, red is heat, RAM and disk.
  flake.nixosModules.piLeds =
    { config, pkgs, ... }:
    let
      # One read-only page. The asserts fail the build if anything needs a writable one.
      layout = pkgs.writeText "leds.ld" ''
        ENTRY(_start)
        PHDRS { text PT_LOAD FILEHDR PHDRS FLAGS(5); stack PT_GNU_STACK FLAGS(6); }
        SECTIONS
        {
          . = SIZEOF_HEADERS;
          .text : { *(.text .text.* .rodata .rodata.*) } :text
          .dynamic : { *(.dynamic) *(.dynsym) *(.dynstr) *(.hash) *(.gnu.hash) *(.got.plt) } :text
          .writable : { *(.data .data.* .bss .bss.* COMMON .got .igot* .rel.* .init_array*) }
          ASSERT(SIZEOF(.writable) == 0, "leds: writable data or relocations")
          ASSERT(. <= 4096, "leds: larger than one page")
          /DISCARD/ : { *(.ARM.* .comment .note.* .interp) }
        }
      '';

      leds = pkgs.runCommandCC "pi-leds" { } ''
        tar -xf ${config.boot.kernelPackages.kernel.src} --strip-components=3 --wildcards '*/tools/include/nolibc'
        $CC -Oz -mthumb -ffreestanding -nostdlib -fPIE -pie -fomit-frame-pointer \
          -fstack-protector-strong -mtp=cp15 -mstack-protector-guard=tls -mstack-protector-guard-offset=0 \
          -Wl,--gc-sections,--hash-style=gnu,-z,nosectionheader \
          -Inolibc -T ${layout} ${./leds.c} -lgcc -o "$out"
      '';
    in
    {
      systemd = {
        services.pi-leds = {
          wantedBy = [ "multi-user.target" ];
          serviceConfig = {
            Type = "exec";
            WorkingDirectory = "/sys/class/leds";
            Restart = "on-failure";
            TimerSlackNSec = "1s";
          };
          # An empty environment keeps the stack inside one page.
          script = ''
            printf -v hour '%(%H)T' -1
            if (( 10#$hour >= 7 && 10#$hour < 19 )); then
              exec -c ${leds} day
            fi
            exec -c ${leds} night
          '';
        };

        # Restart even if the daytime monitor is already running.
        services.pi-leds-sync = {
          startAt = "07,19:00:00";
          script = "systemctl --no-block restart pi-leds.service";
        };
        timers.pi-leds-sync.timerConfig = {
          OnClockChange = true;
          AccuracySec = "1s";
        };
      };
    };
}
