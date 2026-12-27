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
    in
    {
      imports = [ "${modulesPath}/installer/sd-card/sd-image.nix" ];

      boot = {
        kernelParams = [ "console=tty0" ];

        loader = {
          grub.enable = false;
          generic-extlinux-compatible.enable = true;
        };
      };

      hardware.enableRedistributableFirmware = lib.mkForce false;

      fileSystems."/".options = [ "noatime" ];

      sdImage = {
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
