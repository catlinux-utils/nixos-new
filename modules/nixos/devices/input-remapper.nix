# upstream keeps udev rules off (hotplug issue); devices still work
{
  lib,
  config,
  ...
}:
{
  options.cfg.input-remapper.enable = lib.mkEnableOption "input-remapper, input-device button remapping";

  config = lib.mkIf config.cfg.input-remapper.enable {
    services.input-remapper.enable = true;
  };
}
