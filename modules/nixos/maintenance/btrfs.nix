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

  # Self-gating: switches set on hosts whose generated hardware config isn't
  # installed yet (placeholder, no fileSystems) stay assertion-clean.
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
          # btrfs-progs isn't pulled in by anything else (autoScrub uses an
          # absolute store path) — without this the unit fails with
          # "command not found"
          path = [ pkgs.btrfs-progs ];
          serviceConfig.Type = "oneshot";
          script = "btrfs balance start -dusage=50 /";
        };
      };
}
