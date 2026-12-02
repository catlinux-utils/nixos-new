{
  lib,
  ...
}:
let
  # Home switches default ON — hosts opt OUT. mkEnableOption defaults to false,
  # so the `//` override is the one deviation from the system-side convention.
  mkEnable = description: lib.mkEnableOption description // { default = true; };
in
{
  # Home-manager feature options, declared in the NixOS tree so hosts set every
  # knob under the single cfg.* namespace; home modules are option-less and read
  # these via osConfig.cfg.home.*. Most default true (hosts opt OUT) and gate on
  # cfg.desktop.enable home-side, so headless hosts stay clean.
  options.cfg.home = {
    shell.enable = mkEnable "zsh + catlinux theme + modern CLI tools";

    git = {
      enable = mkEnable "git + delta + lfs";
      name = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "git user.name (null = not set).";
      };
      email = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "git user.email (null = not set).";
      };
    };

    terminal.enable = mkEnable "kitty terminal";

    neovim.enable = mkEnable "Neovim as the default editor";

    xdg.enable = mkEnable "XDG base dirs, user dirs and mime defaults";

    tools.enable = mkEnable "home-manager CLI in the user environment";

    direnv.enable = mkEnable "direnv + nix-direnv (per-project dev shells)";

    nix-index.enable = mkEnable "nix-index database + comma (command-not-found, `,pkg` runner)";

    gpg.enable = mkEnable "gpg + gpg-agent with ssh-agent support";

    ssh.enable = mkEnable "ssh client defaults (agent, connection multiplexing)";

    password-store.enable = mkEnable "pass (password store; pairs with gpg)";

    tmux.enable = lib.mkEnableOption "tmux — opt-in; hosts that serve ssh sessions flip this on";

    obs.enable = lib.mkEnableOption "OBS Studio — opt-in screen recording";

    # desktop app bundles — droppable per host; the installer ISO turns all off
    vscode.enable = mkEnable "VS Code with the profile's settings and extensions";

    desktopApps.enable = mkEnable "nemo-with-extensions and gparted (Pinta lives in pinta.enable)";

    brave.enable = mkEnable "Brave browser";

    mpv.enable = mkEnable "mpv media player";

    pinta.enable = mkEnable "Pinta image editor (split from the desktopApps bundle — pulls dotnet)";

    yt-dlp.enable = mkEnable "yt-dlp in the CLI bundle (pulls the deno runtime — heavy)";

    prefetchTools.enable = mkEnable "nix-prefetch-git/-github CLIs (their nix-*-dev closure is heavy)";

    theming = {
      enable = lib.mkEnableOption ''
        Runtime wallpaper theming (matugen): one palette extracted from the
        running wallpaper feeds the quickshell bar, kitty, mako, gtk, rofi
        and hyprlock. waypaper is the wallpaper picker; needs a wallpaper
        to be set.
      '';
      wallpapers = lib.mkOption {
        type = lib.types.listOf lib.types.path;
        default = [ ];
        description = ''
          Wallpaper collection installed to ~/Pictures/Wallpapers for the
          waypaper picker. Only used when theming.enable is set.
        '';
      };
      wallpaper = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = ''
          Install-time default wallpaper — seeds ~/.local/state/theming/current
          exactly once (the state copy is authoritative afterwards). On Hyprland
          it also gates hyprpaper; null disables it. Requires theming.enable for
          the seed.
        '';
      };
    };

    hyprland.lock = mkEnable ''
      hypridle + hyprlock screen-lock stack (idle auto-lock, SUPER+L,
      sleep lock). One toggle for the pair — hypridle's lock_cmd invokes
      hyprlock, so they only make sense together. Off also drops
      brightnessctl (the dim listeners' only consumer). Passwordless
      accounts (the installer's live `nixos` user) must turn this off:
      nothing typed unlocks hyprlock against an empty shadow hash.
    '';
  };
}
