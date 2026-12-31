{
  lib,
  config,
  ...
}:
{
  options.cfg.kdeconnect.enable = lib.mkEnableOption "KDE Connect (phone pairing)";

  config = lib.mkIf config.cfg.kdeconnect.enable {
    programs.kdeconnect.enable = true;
  };
}
