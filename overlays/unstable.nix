nixpkgs-unstable: final: prev: {
  unstable = import nixpkgs-unstable {
    # not inherit(prev).system (deprecated alias)
    system = prev.stdenv.hostPlatform.system;
    config.allowUnfree = true;
  };
}
