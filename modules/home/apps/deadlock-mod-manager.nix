{
  lib,
  osConfig,
  pkgs,
  ...
}:

{
  config = lib.mkIf osConfig.cfg.gaming.enable {
    # deadlock-mod-manager is built from Rust + CEF; cfg.cachix.enable on the
    # host makes Nix download the prebuilt binary from the deadlock-mod-manager
    # Cachix cache instead of compiling it from source.
    home.packages = [ pkgs.unstable.deadlock-mod-manager-cef ];
  };
}
