# firmware SB may stay OFF - UKIs signed regardless; input not following nixpkgs (no lzbt in 26.11)
{
  inputs,
  lib,
  config,
  pkgs,
  ...
}:
{
  imports = [ inputs.lanzaboote.nixosModules.lanzaboote ];

  options.cfg.boot.secureBoot = {
    enable = lib.mkEnableOption "UKI boot via lanzaboote (signed UKIs per generation; Secure Boot optional)";

    autoKeys.enable = lib.mkEnableOption ''
      automatic generation and enrollment of the Secure Boot key bundle
      (lanzaboote autoGenerateKeys + autoEnrollKeys): keys are created under
      the pkiBundle directory on first boot and written into the firmware NVRAM
      on the next reboot — the machine afterwards boots only signed artifacts
    '';

    measuredBoot.enable = lib.mkEnableOption ''
      systemd-pcrlock measured boot with a PCR policy (requires Secure Boot and
      TPM2; upstream caps boot generations at 4 with pcrlock — set
      automatically below). TPM2-backed LUKS auto-unlock via measuredBoot's
      autoCryptenroll stays a per-host follow-up: it needs the real LUKS
      device (Phase 2 disk decisions)
    '';
  };

  config = lib.mkIf config.cfg.boot.secureBoot.enable {
    cfg.boot.enable = lib.mkDefault true;

    boot.loader.systemd-boot.enable = lib.mkForce false;
    boot.loader.efi.canTouchEfiVariables = lib.mkDefault true;

    boot.lanzaboote = {
      enable = true;
      pkiBundle = "/var/lib/sbctl";
      configurationLimit = lib.mkDefault (
        if config.cfg.boot.secureBoot.measuredBoot.enable then 4 else 5
      );

      measuredBoot = lib.mkIf config.cfg.boot.secureBoot.measuredBoot.enable {
        enable = true;
        pcrs = lib.mkDefault [
          0
          2
          4
          7
        ];
      };

      autoGenerateKeys.enable = lib.mkIf config.cfg.boot.secureBoot.autoKeys.enable true;
      autoEnrollKeys.enable = lib.mkIf config.cfg.boot.secureBoot.autoKeys.enable true;
    };

    # prepare-sb-auto-enroll runs `sbctl enroll-keys`, which requires
    # /var/lib/sbctl/GUID. That file is created by generate-sb-keys
    # (`sbctl create-keys`), but generate-sb-keys is condition-skipped whenever
    # /var/lib/sbctl/keys already exists — so if keys exist without GUID
    # (inconsistent state), prepare would fail with "open /var/lib/sbctl/GUID:
    # no such file or directory". Require GUID before enrolling so the service
    # skips gracefully instead of failing.
    systemd.services.prepare-sb-auto-enroll = lib.mkIf config.cfg.boot.secureBoot.autoKeys.enable {
      unitConfig.ConditionPathExists = lib.mkForce [
        "${config.boot.lanzaboote.pkiBundle}/GUID"
        "!${config.boot.loader.efi.efiSysMountPoint}/loader/keys/auto/PK.auth"
        "!${config.boot.loader.efi.efiSysMountPoint}/loader/keys/auto/KEK.auth"
        "!${config.boot.loader.efi.efiSysMountPoint}/loader/keys/auto/db.auth"
      ];
    };
    environment.systemPackages = [ pkgs.sbctl ];
  };
}
