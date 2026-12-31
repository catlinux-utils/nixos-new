# fleet git identity (mkDefault); cfg.user.name/repo.remote stay per-host (script-parsed)
{
  lib,
  ...
}:
{
  cfg.home.git = {
    name = lib.mkDefault "cat";
    email = lib.mkDefault "88453875+PolskiKocurek@users.noreply.github.com";
  };
}
