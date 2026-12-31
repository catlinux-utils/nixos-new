# reference decrypted files via .path, never the value (store-leak)
{
  inputs,
  lib,
  config,
  ...
}:
{
  imports = [ inputs.sops-nix.nixosModules.sops ];

  options.cfg.secrets.enable = lib.mkEnableOption "sops-nix secrets (age key derived from the SSH host key)";

  config = lib.mkIf config.cfg.secrets.enable {
    # age derived from SSH host key; no key enrollment step
    sops.age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];

    sops.defaultSopsFile = ../../secrets/secrets.yaml;
  };
}
