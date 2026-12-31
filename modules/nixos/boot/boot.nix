{
  lib,
  config,
  pkgs,
  ...
}:
{
  options.cfg.boot = {
    enable = lib.mkEnableOption "the loader base — ESP at /efi, silent console, zram (systemd-boot is the fallback loader; cfg.boot.secureBoot replaces it with signed UKIs)";

    zenKernel.enable = lib.mkEnableOption "the zen kernel (linuxPackages_zen)";

    plymouth = {
      enable = lib.mkEnableOption "the Plymouth boot splash";
      theme = lib.mkOption {
        type = lib.types.str;
        default = "tribar";
        description = "Plymouth theme name.";
      };
    };
  };

  config = lib.mkIf config.cfg.boot.enable {
    boot.loader = {
      systemd-boot = {
        enable = true;
        configurationLimit = 10;
      };
      efi = {
        canTouchEfiVariables = true;
        efiSysMountPoint = "/efi";
      };
    };

    boot.initrd.systemd.enable = true;
    boot.tmp.cleanOnBoot = true;

    boot.consoleLogLevel = 3;
    boot.kernelParams = [ "quiet" ];

    boot.kernelPackages = lib.mkIf config.cfg.boot.zenKernel.enable pkgs.linuxPackages_zen;

    boot.plymouth = lib.mkIf config.cfg.boot.plymouth.enable {
      enable = true;
      theme = config.cfg.boot.plymouth.theme;
    };

    zramSwap = {
      enable = true;
      algorithm = "zstd";
    };
  };
}
