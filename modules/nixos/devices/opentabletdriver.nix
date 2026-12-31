# upstream blacklists conflicting wacom/hid-uclogic modules
{
  lib,
  config,
  ...
}:
{
  options.cfg.opentabletdriver.enable = lib.mkEnableOption "OpenTabletDriver, the drawing-tablet driver";

  config = lib.mkIf config.cfg.opentabletdriver.enable {
    hardware.opentabletdriver.enable = true;
  };
}
