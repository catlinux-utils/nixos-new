# same machine as desktop; only the dropped switches live here
# (hostname is forced to desktop-lite; mkHost received hostname = "desktop")
{
  lib,
  ...
}:
{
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
