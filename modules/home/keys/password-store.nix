{
  lib,
  cfg,
  ...
}:
{
  config = lib.mkIf cfg.home.password-store.enable {
    # first use: pass init <gpg-id>
    programs.password-store.enable = true;
  };
}
