{
  lib,
  config,
  pkgs,
  ...
}:
{
  options.cfg.user = {
    name = lib.mkOption {
      type = lib.types.str;
      default = "cat";
      description = "Name of the main (and only) user account.";
    };
    fullName = lib.mkOption {
      type = lib.types.str;
      default = "cat";
      description = "Full name (GECOS) of the main user.";
    };
    initialPassword = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = "cat";
      description = ''
        Plaintext password applied at first deploy only (`users.users.<name>.initialPassword`).
        Default is "cat" (replace with your own in the host file).
        Leave null only when SSH keys for the main user are already in place:
        with no password set the account is locked — key-SSH works, but sudo,
        console and display-manager login all fail.
      '';
    };
  };

  config = {
    # must be a valid /etc/shells entry
    programs.zsh.enable = true;

    users.users.${config.cfg.user.name} = {
      isNormalUser = true;
      description = config.cfg.user.fullName;
      extraGroups = [ "wheel" ];
      shell = pkgs.zsh;
      # mkDefault: installer's empty password must win
      initialPassword = lib.mkIf (config.cfg.user.initialPassword != null) (
        lib.mkDefault config.cfg.user.initialPassword
      );
    };
  };
}
