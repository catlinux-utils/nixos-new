# no PAM wiring needed: fprintAuth defaults to this switch
{
  lib,
  config,
  ...
}:
{
  options.cfg.fprintd.enable = lib.mkEnableOption "fprintd (fingerprint login; enroll with fprintd-enroll)";

  config = lib.mkIf config.cfg.fprintd.enable {
    services.fprintd.enable = true;
  };
}
