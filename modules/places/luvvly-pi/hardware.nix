{
  # Raspberry Pi 2 v1.1, build the card with:
  # nix build .#nixosConfigurations.luvvly-pi.config.system.build.sdImage
  flake.nixosModules.luvvlyPiHardware =
    {
      config,
      lib,
      modulesPath,
      pkgs,
      ...
    }:
    let
      extlinux = config.boot.loader.generic-extlinux-compatible;
      firmware = "${pkgs.raspberrypifw}/share/raspberrypi/boot";

      configTxt = pkgs.writeText "config.txt" ''
        kernel=u-boot.bin
        enable_uart=1
        gpu_mem=16
      '';

      kernel = pkgs.linux_latest.override {
        defconfig = "bcm2835_defconfig";
        autoModules = false;
        structuredExtraConfig =
          lib.genAttrs [
            # Otherwise the Pi 1 support makes the kernel target ARMv6K.
            "ARCH_MULTI_V6"
            "BCMGENET"
            "BCM2711_THERMAL"
            "DRM_V3D"
            "HW_RANDOM_IPROC_RNG200"
            "USB_LAN78XX"
            "USB_GADGET"
            "USB_OTG"
            "INPUT_MOUSE"
            "INPUT_JOYSTICK"
            "MEDIA_SUPPORT"
            "WIRELESS"
            "WLAN"
            "BT"
            "STAGING"
            "INFINIBAND"
            "XEN"
            "NVME_TARGET"
            "NFS_FS"
            "NFSD"
            "F2FS_FS"
            "ISO9660_FS"
            "UDF_FS"

            "MODULE_COMPRESS_XZ"
            "ZRAM_BACKEND_842"
            "ZRAM_BACKEND_LZ4HC"
            "ZRAM_BACKEND_DEFLATE"
            "ZRAM_BACKEND_LZO"
            "ZRAM_WRITEBACK"
            "ZRAM_MULTI_COMP"

            # All three keep per-page metadata on 32-bit ARM.
            "MEM_ALLOC_PROFILING"
            "IDLE_PAGE_TRACKING"
            "DAMON"
            "FTRACE"
            "DYNAMIC_DEBUG"
            "PM_DEBUG"
            "KFENCE"
            "KGDB"
            "BPF_LSM"
            "DEBUG_INFO_BTF"
            "DEBUG_INFO_DWARF_TOOLCHAIN_DEFAULT"
          ] (_: lib.mkForce lib.kernel.no)
          // lib.genAttrs [
            "SMP"
            "NEON"
            "KERNEL_MODE_NEON"
            "USB_DWC2_HOST"
            "MODULE_COMPRESS_ZSTD"
            "AUTOFS_FS"
            "MISC_FILESYSTEMS"
            "EROFS_FS"
            "OVERLAY_FS"
            "CRYPTO_USER_API_HASH"
            "BLK_DEV_LOOP"
            "SECURITY"
            "SECURITY_LANDLOCK"
            "SECURITY_YAMA"
            "CC_OPTIMIZE_FOR_PERFORMANCE"
            "DEBUG_INFO_NONE"
          ] (_: lib.mkForce lib.kernel.yes)
          // lib.genAttrs [
            "NF_CONNTRACK"
            "NF_TABLES"
            "NFT_COMPAT"
            "NETFILTER_XT_MATCH_CONNTRACK"
            "NETFILTER_XT_MATCH_PKTTYPE"
            "NETFILTER_XT_TARGET_LOG"
            "IP_NF_IPTABLES"
            "IP_NF_MATCH_RPFILTER"
            "IP_NF_TARGET_REJECT"
            "IP6_NF_IPTABLES"
            "IP6_NF_MATCH_RPFILTER"
            "IP6_NF_TARGET_REJECT"
            "TUN"
            "NFT_NAT"
            "NFT_MASQ"
            "NFT_CT"
            "NETFILTER_XT_MARK"
            "NETFILTER_XT_CONNMARK"
            "NETFILTER_XT_TARGET_MASQUERADE"
            "NET_SCH_FQ_CODEL"
          ] (_: lib.kernel.module)
          // {
            LOG_BUF_SHIFT = lib.mkForce (lib.kernel.freeform "18");
          };
      };
    in
    {
      imports = [ "${modulesPath}/installer/sd-card/sd-image.nix" ];

      boot = {
        kernelPackages = pkgs.linuxPackagesFor kernel;
        kernelParams = [
          "console=tty0"
          "cpufreq.default_governor=performance"
          "panic=10"
        ];
        initrd = {
          includeDefaultModules = false;
          compressorArgs = [ "-19" ];
          systemd = {
            tpm2.enable = false;
            fido2.enable = false;
          };
        };

        loader = {
          timeout = 1;
          grub.enable = false;
          generic-extlinux-compatible.enable = true;
        };
      };

      hardware = {
        enableAllHardware = lib.mkForce false;
        deviceTree.filter = "bcm2836-rpi-2-b.dtb";
      };

      fileSystems = {
        "/" = lib.mkForce {
          device = "none";
          fsType = "tmpfs";
          options = [
            "size=256M"
            "mode=755"
          ];
        };

        "/persist" = {
          device = "/dev/disk/by-label/NIXOS_SD";
          fsType = "ext4";
          neededForBoot = true;
          options = [
            "noatime"
            "commit=30"
          ];
        };

        "/nix" = {
          device = "/persist/nix";
          fsType = "none";
          options = [ "bind" ];
        };

        "/boot" = {
          device = "/persist/boot";
          fsType = "none";
          options = [ "bind" ];
        };
      };

      systemd = {
        settings.Manager.RuntimeWatchdogSec = "30s";

        network.links."10-ethernet" = {
          matchConfig.Driver = "smsc95xx";
          linkConfig = {
            NamePolicy = "keep kernel database onboard slot path";
            AlternativeNamesPolicy = "database onboard slot path mac";
            MACAddressPolicy = "persistent";
            # 64K packets make everything else wait 5 ms at 100 Mb/s
            GenericSegmentOffloadMaxBytes = 8192;
          };
        };
      };

      sdImage = {
        expandOnBoot = false;
        nixPathRegistrationFile = "/persist/nix-path-registration";

        populateFirmwareCommands = ''
          cp ${firmware}/{bootcode.bin,fixup*.dat,start*.elf,bcm2709-rpi-2-b.dtb} firmware/
          cp ${pkgs.ubootRaspberryPi2}/u-boot.bin firmware/u-boot.bin
          cp ${configTxt} firmware/config.txt
        '';

        populateRootCommands = ''
          mkdir -p files/boot
          ${extlinux.populateCmd} -c ${config.system.build.toplevel} -d files/boot
        '';
      };
    };
}
