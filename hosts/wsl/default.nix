# never touch boot.loader* - WSL/Windows own boot, graphics, audio, networking
{
  inputs,
  config,
  ...
}:
{
  imports = [ inputs.nixos-wsl.nixosModules.wsl ];

  # first-install marker — do NOT bump together with the nixpkgs pin
  system.stateVersion = "26.05";

  wsl = {
    enable = true;
    defaultUser = config.cfg.user.name;
  };

  cfg = {
    # must stay on WSL fs (never /mnt/c, too slow for nix)
    nh.flakeDir = "/home/${config.cfg.user.name}/nixos";

    # no firewall (would block Windows->WSL); passwordless sudo, no initialPassword needed
    networking.firewall.enable = false;
    compat.nix-ld.enable = true;
  };
}
