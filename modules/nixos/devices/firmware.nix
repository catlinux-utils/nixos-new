{
  lib,
  config,
  ...
}:
{
  options.cfg.firmware.enable = lib.mkEnableOption "firmware: fwupd updates + redistributable firmware blobs";

  config = lib.mkIf config.cfg.firmware.enable {
    services.fwupd.enable = true;
    hardware.enableRedistributableFirmware = true;
  };
}
