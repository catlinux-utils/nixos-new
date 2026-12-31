# LAN streaming is the point
{
  lib,
  config,
  ...
}:
{
  options.cfg.sunshine.enable = lib.mkEnableOption "Sunshine, the game-stream host";

  config = lib.mkIf config.cfg.sunshine.enable {
    services.sunshine = {
      enable = true;
      # LAN streaming is the point; a host can still override to closed
      openFirewall = lib.mkDefault true;
    };
  };
}
