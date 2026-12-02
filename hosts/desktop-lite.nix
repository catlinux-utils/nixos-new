# `desktop-lite` is the same machine as `desktop` with the heavy/peripheral
# features dropped (gaming + 32-bit GL, ollama's ROCm closure, printing,
# kdeconnect, geolocation, tailscale). It is assembled as `desktop` plus this
# override module (mkHost `extraModules`) so the base profile, hardware config
# and theming stay single-sourced — only the dropped switches live here.
{
  lib,
  ...
}:
{
  # mkHost derives hostName from the host directory it loaded (`desktop`)
  networking.hostName = lib.mkForce "desktop-lite";

  cfg = {
    gaming.enable = lib.mkForce false;
    ollama.enable = lib.mkForce false;
    kdeconnect.enable = lib.mkForce false;
    printing.enable = lib.mkForce false;
    geolocation.enable = lib.mkForce false;
    tailscale.enable = lib.mkForce false;
  };
}
