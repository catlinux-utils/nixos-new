{
  lib,
  config,
  ...
}:
{
  options.cfg.backup = {
    restic.jobs = lib.mkOption {
      type = lib.types.attrsOf lib.types.anything;
      default = { };
      description = ''
        Restic backup jobs, assigned verbatim to `services.restic.backups`
        (options verified on 26.05: `repository`/`repositoryFile`, `passwordFile`,
        `environmentFile`, `paths`, `pruneOpts`, `timerConfig`, ...). Credentials
        must come from sops-decrypted files — set `passwordFile` /
        `environmentFile` to `config.sops.secrets.<name>.path`, never to an
        interpolated value (store-leak rule, AGENTS.md).
      '';
    };

    borg.jobs = lib.mkOption {
      type = lib.types.attrsOf lib.types.anything;
      default = { };
      description = ''
        Borg backup jobs, assigned verbatim to `services.borgbackup.jobs`.
        Credentials via `encryption.passCommand` / `environment` must reference
        sops-decrypted files (`config.sops.secrets.<name>.path`), never an
        interpolated value — same store-leak rule.
      '';
    };
  };

  config = {
    # service wiring, timers, assertions are upstream's; empty job sets produce
    # no units, so a host opts in simply by defining jobs (credentials must be
    # sops-encrypted files)
    services.restic.backups = config.cfg.backup.restic.jobs;

    services.borgbackup.jobs = config.cfg.backup.borg.jobs;
  };
}
