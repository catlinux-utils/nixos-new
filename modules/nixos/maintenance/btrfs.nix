{
  lib,
  config,
  pkgs,
  ...
}:
{
  options.cfg.storage.btrfs = {
    enable = lib.mkEnableOption ''
      Btrfs maintenance: weekly scrub + monthly balance. For Btrfs hosts; hosts
      pick the aggressiveness via cfg.storage.btrfs.light (laptop).
    '';

    light = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = ''
        Lighter schedule for battery/portable machines: monthly scrub, no
        balance timer. Only applies when cfg.storage.btrfs.enable is set.
      '';
    };
  };

  # self-gating: stays assertion-clean on placeholder hardware configs
  config =
    lib.mkIf
      (
        config.cfg.storage.btrfs.enable
        && lib.any (fs: fs.fsType or "" == "btrfs") (builtins.attrValues config.fileSystems)
      )
      {
        services.btrfs.autoScrub = {
          enable = true;
          interval = if config.cfg.storage.btrfs.light then "monthly" else "weekly";
        };

        systemd.timers.btrfs-balance = lib.mkIf (!config.cfg.storage.btrfs.light) {
          wantedBy = [ "timers.target" ];
          timerConfig = {
            OnCalendar = "monthly";
            Persistent = true;
          };
        };
        systemd.services.btrfs-balance = lib.mkIf (!config.cfg.storage.btrfs.light) {
          wantedBy = [ "btrfs-balance.timer" ];
          # needed: autoScrub uses absolute store path, unit fails without it
          path = [ pkgs.btrfs-progs ];
          serviceConfig.Type = "oneshot";
          script = "btrfs balance start -dusage=50 /";
        };
      };
}
