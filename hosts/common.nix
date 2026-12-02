# Fleet-wide git commit identity, imported by lib/mkHost.nix for every host.
# `mkDefault`, so a host that genuinely differs can override it in its own
# default.nix. User/locale defaults live in modules/nixos/core/{users,locale}.nix;
# `cfg.user.name` and `cfg.repo.remote` stay explicit in each host file because
# scripts/nixos-copy-repo parses them from there (no flake eval on the live CD).
{
  lib,
  ...
}:
{
  cfg.home.git = {
    name = lib.mkDefault "ThePolishcat";
    email = lib.mkDefault "88453875+PolskiKocurek@users.noreply.github.com";
  };
}
