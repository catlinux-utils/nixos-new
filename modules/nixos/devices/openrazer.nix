{
  lib,
  config,
  ...
}:
{
  options.cfg.openrazer.enable = lib.mkEnableOption "OpenRazer, the Razer-peripheral daemon";

  config = lib.mkIf config.cfg.openrazer.enable {
    hardware.openrazer.enable = true;

    hardware.openrazer.users = [ config.cfg.user.name ];
  };
}
