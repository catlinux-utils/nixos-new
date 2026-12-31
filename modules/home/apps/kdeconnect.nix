{
  lib,
  osConfig,
  ...
}:
{
  config = lib.mkIf osConfig.cfg.kdeconnect.enable {
    services.kdeconnect.enable = true;
  };
}
