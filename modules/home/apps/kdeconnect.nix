{
  lib,
  cfg,
  ...
}:
{
  config = lib.mkIf cfg.kdeconnect.enable {
    services.kdeconnect.enable = true;
  };
}
