# live ISO: mkHost host built as image; embeds the COMMITTED tree - commit before building
{
  lib,
  config,
  pkgs,
  inputs,
  self,
  ...
}:
let
  # via inputs, not pkgs arg: forcing pkgs here recurses infinitely
  nixosModules = inputs.nixpkgs + "/nixos/modules";

  repoSrc = self;
  repoDest = "/home/${config.cfg.user.name}/github/nixos";
in
{
  imports = [
    (nixosModules + "/profiles/base.nix")
    (nixosModules + "/profiles/installation-device.nix")
  ];

  disabledModules = [
    (nixosModules + "/installer/cd-dvd/channel.nix")
    (nixosModules + "/installer/cd-dvd/clone-config.nix")
  ];

  cfg = {
    user = {
      name = "nixos";
      fullName = "Live installer (nixos)";
      initialPassword = null;
    };

    desktop.hyprland.enable = true;
    home = {
      theming.enable = true;
      theming.wallpapers = [
        ../../wallpapers/dusk.png
        ../../wallpapers/dawn.png
        ../../wallpapers/moss.png
        ../../wallpapers/ember.png
      ];
      theming.wallpaper = ../../wallpapers/dusk.png;

      # no lock: passwordless nixos user cannot unlock hyprlock
      hyprland.lock = false;

      vscode.enable = false;
      mpv.enable = false;
      pinta.enable = false;
      yt-dlp.enable = false;
      prefetchTools.enable = false;
    };

    networking = {
      networkManager.enable = true;
      resolved.enable = true;
      firewall.enable = false;
    };
  };

  home-manager.users.${config.cfg.user.name}.systemd.user.services.installer-guide = {
    Unit = {
      Description = "Open the install guide (~/github/nixos/docs/INSTALL.md)";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      Type = "simple";
      ExecStartPre = "${pkgs.bash}/bin/bash -c 'for i in $(seq 1 150); do [ -n \"$$WAYLAND_DISPLAY\" ] && [ -S \"$$XDG_RUNTIME_DIR/$$WAYLAND_DISPLAY\" ] && exit 0; sleep 0.1; done; echo \"no wayland socket ($$WAYLAND_DISPLAY in $$XDG_RUNTIME_DIR)\" >&2; exit 1'";
      ExecStart = "${pkgs.kitty}/bin/kitty ${pkgs.bat}/bin/bat %h/github/nixos/docs/INSTALL.md";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  # greetd autologin; GDM off (two DMs collide)
  services.displayManager.gdm.enable = false;
  services.greetd = {
    enable = true;
    useTextGreeter = true;
    settings = {
      initial_session = {
        # mirror uwsm session Exec; bare binary trips a warning
        command = "${lib.getExe pkgs.uwsm} start -e -D Hyprland hyprland.desktop";
        user = config.cfg.user.name;
      };
      default_session = {
        command = "${lib.getExe pkgs.tuigreet} --time --asterisks";
        user = "greeter";
      };
    };
  };

  fonts.packages = lib.mkForce (
    with pkgs;
    [
      jetbrains-mono
      nerd-fonts.symbols-only
      noto-fonts
      noto-fonts-color-emoji
    ]
  );
  fonts.fontconfig.confPackages = [
    (pkgs.writeTextDir "etc/fonts/conf.d/69-jetbrainsmono-nerd-alias.conf" ''
      <?xml version="1.0"?>
      <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
      <fontconfig>
        <match target="pattern">
          <test qual="any" name="family"><string>JetBrainsMono Nerd Font</string></test>
          <edit name="family" mode="prepend" binding="same"><string>JetBrains Mono</string></edit>
        </match>
      </fontconfig>
    '')
  ];

  networking.modemmanager.enable = false;

  boot.loader.grub.enable = lib.mkImageMediaOverride false;
  fileSystems."/" = lib.mkImageMediaOverride {
    fsType = "tmpfs";
    options = [ "mode=0755" ];
  };

  boot.zfs.forceImportRoot = false;

  zramSwap = {
    enable = true;
    algorithm = "zstd";
  };

  environment.systemPackages = with pkgs; [
    git
    virt-what

    dmidecode
    lshw

    exfatprogs

    htop
    btop
    ncdu
    mtr
    iperf3
    ethtool
    lsof
  ];

  services.spice-vdagentd.enable = true;
  services.qemuGuest.enable = true;
  virtualisation.vmware.guest.enable = pkgs.stdenv.hostPlatform.isx86;
  virtualisation.hypervGuest.enable =
    pkgs.stdenv.hostPlatform.isx86 || pkgs.stdenv.hostPlatform.isAarch64;
  services.xe-guest-utilities.enable = pkgs.stdenv.hostPlatform.isx86;
  virtualisation.virtualbox.guest.enable = false;

  services.haveged.enable = true;

  system.activationScripts.installerRepo = lib.stringAfter [ "users" "groups" ] ''
    if [ ! -e ${repoDest} ]; then
      mkdir -p /home/${config.cfg.user.name}/github
      cp -R ${repoSrc} ${repoDest}
      chown -R ${config.cfg.user.name}:users ${repoDest}
      chmod -R u+w ${repoDest}
    fi
  '';

  # first-install marker — do NOT bump together with the nixpkgs pin
  system.stateVersion = "26.05";

  image.modules.iso = {
    swapDevices = lib.mkImageMediaOverride [ ];
    boot.initrd.luks.devices = lib.mkImageMediaOverride { };

    isoImage = {
      makeEfiBootable = true;
      makeUsbBootable = true;
      makeBiosBootable = false;
      volumeID = "nixos-nixos-new"; # ≤32 chars — stage 1 mounts the CD by it
      configurationName = "nixos-new";
      appendToMenuLabel = " Live";
      squashfsCompression = "zstd -Xcompression-level 6";
      # compressImage = true;                  # whole-ISO zstd → .iso.zst
      # includeSystemBuildDependencies = true; # offline installs (large ISO)
      grubTheme = null;
    };
  };
}
