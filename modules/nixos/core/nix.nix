{
  config,
  pkgs,
  inputs,
  ...
}:
{
  nix = {
    package = pkgs.lixPackageSets.latest.lix;

    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      auto-optimise-store = true;
      trusted-users = [
        "root"
        config.cfg.user.name
      ];
      # dev-shell deps survive GC (pairs with direnv)
      keep-outputs = true;
      keep-derivations = true;
    };

    # nixpkgs# resolves to the pinned input
    registry.nixpkgs.flake = inputs.nixpkgs;

    channel.enable = false;
    nixPath = [ "nixpkgs=flake:nixpkgs" ];
  };

  nixpkgs.config.allowUnfree = true;
}
