{
  lib,
  config,
  ...
}:
{
  options.cfg.storage.enable = lib.mkEnableOption "storage maintenance (weekly fstrim, smartd)";

  config = lib.mkIf config.cfg.storage.enable {
    services.fstrim.enable = true;

    services.smartd.enable = true;
  };
}
