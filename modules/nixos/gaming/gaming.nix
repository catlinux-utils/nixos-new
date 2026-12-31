{
  lib,
  config,
  pkgs,
  ...
}:
{
  options.cfg.gaming.enable = lib.mkEnableOption "gaming (Steam, gamescope, GameMode, MangoHud)";

  config = lib.mkIf config.cfg.gaming.enable {
    cfg.graphics.enable = lib.mkDefault true;
    cfg.graphics.enable32Bit = lib.mkDefault true;

    programs.steam = {
      enable = true;
      gamescopeSession.enable = true;
    };

    hardware.steam-hardware.enable = true;
    programs.gamemode.enable = true;

    # no programs.mangohud module in 26.05: package + %command% prefix
    environment.systemPackages = [ pkgs.mangohud ];

    hardware.xpadneo.enable = true;
  };
}
