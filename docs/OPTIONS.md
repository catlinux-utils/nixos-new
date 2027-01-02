# Options — the complete `cfg.*` reference

Every `cfg.*` knob a host can set. Declared in `modules/nixos/` (home-feature
options in `modules/nixos/home-options.nix`); hosts set them in their host file.
Re-derive: `grep -rn "options.cfg" modules/nixos/`.

Feature switches default **off**; home-feature options default **on** unless
noted. Names hyphenated only when verbatim upstream (`nix-ld`, `yt-dlp`…),
else camelCase ([AGENTS.md](../AGENTS.md) has the rule). The installer ISO
consumes options too but is an image, so it isn't in the matrices.

## Always on (no switch)

These modules apply on every host — only their value options are configurable:

| Module | Options (type, default) | Effect |
|---|---|---|
| `core/logging.nix` | — | journald: persistent storage + size cap |
| `core/nix.nix` | — | Lix, flakes, allowUnfree, store optimisation, pinned registry, no channels, GC-survivor settings for direnv |
| `core/nh.nix` | `cfg.nh.flakeDir` (path, `/etc/nixos`; mkHost defaults it to `/home/<user>/github/nixos`) | `nh` CLI + daily GC (`--keep 5 --keep-since 3d`); flake path via `NH_FLAKE` |
| `core/locale.nix` | `cfg.locale.timeZone` (str, `Europe/Warsaw`) · `cfg.locale.defaultLocale` (str, `pl_PL.UTF-8`) · `cfg.locale.keyboard` (str, `pl`) | timezone; Polish system language (LANG + all LC_* categories, so localized apps, date/number/currency formatting and collation); console + X/Wayland keymap |
| `core/users.nix` | `cfg.user.name` (str, `cat`) · `cfg.user.fullName` (str, `cat`) · `cfg.user.initialPassword` (nullOr str, `"cat"`) | creates the main user (wheel, zsh login shell); password only for first deploy |
| `mkHost.nix` (lib/) | `cfg.repo.remote` (nullOr str, `null`) | origin URL for the flake working copy; `scripts/nixos-copy-repo` reads it from the host file and preconfigures the delivered copy's git (origin + main tracking, owned by `cfg.user.name`) — hardware-configuration changes can then be committed and pushed from the host (identity: `cfg.home.git`) |

## System feature switches

Default off unless noted. "On" = hosts currently setting it.

`desktop-lite` has no column: `desktop` + override force-disabling gaming,
ollama, kdeconnect, printing, geolocation, tailscale.

| Option | Turns on | desktop | laptop | server | wsl |
|---|---|:---:|:---:|:---:|:---:|
| `cfg.boot.enable` | loader base: ESP at `/efi` (both loaders), EFI vars, silent boot, zram (systemd-boot is the fallback loader — UKIs via `cfg.boot.secureBoot.enable` replace it) | ✓ | ✓ | ✓ | – (WSL owns boot) |
| `cfg.boot.zenKernel.enable` | zen kernel (`linuxPackages_zen`) | ✓ | – | – | – |
| `cfg.boot.plymouth.enable` | Plymouth boot splash (theme: `cfg.boot.plymouth.theme`) | ✓ | ✓ | – | – |
| `cfg.boot.memtest.enable` | Memtest86+ boot menu entry (activation script with lanzaboote; sbctl-signed when Secure Boot is on) | ✓ | – | – | – |
| `cfg.networking.networkManager.enable` | NetworkManager | ✓ | ✓ | – | – |
| `cfg.networking.firewall.enable` (default **on**) | nftables firewall; ports via sub-options below | ✓ | ✓ | ✓ | ✗ (set false — Windows filters) |
| `cfg.networking.resolved.enable` | systemd-resolved with DNS-over-TLS (Cloudflare upstreams) | ✓ | ✓ | ✓ | – |
| `cfg.chrony.enable` | chrony time sync, NTS on (Cloudflare NTS servers) — replaces systemd-timesyncd (upstream mkForce-disables it) | – | – | ✓ | – |
| `cfg.audio.enable` | PipeWire + rtkit | ✓ | ✓ | – | – (WSLg) |
| `cfg.graphics.enable` | OpenGL/VA-API base stack | ✓ | ✓ | – | – |
| `cfg.ssh.enable` | OpenSSH, keys only | ✓ | ✓ | ✓ | – |
| `cfg.virtualisation.docker.enable` | Docker + weekly auto-prune, docker group | – | – | ✓ | – |
| `cfg.virtualisation.podman.enable` | rootless Podman + docker-compatible socket, distrobox; assertion: not together with docker | – | – | – | – |
| `cfg.virtualisation.libvirt.enable` | libvirtd + virt-manager, libvirtd group | – | – | – | – |
| `cfg.virtualisation.waydroid.enable` | Waydroid Android container (upstream auto-picks the nftables flavor under our nftables firewall) — dormant | – | – | – | – |
| `cfg.gaming.enable` | Steam + gamescope, GameMode, MangoHud, xpadneo; mkDefaults `graphics.enable32Bit` | ✓ | – | – | – |
| `cfg.ollama.enable` | Ollama local-LLM server (ROCm build when `rocmGfx` is set) | ✓ | – | – | – |
| `cfg.kdeconnect.enable` | KDE Connect package + firewall 1714–1764; the HM daemon rides the same switch | ✓ | ✓ | – | – |
| `cfg.sandbox.flatpak.enable` | Flatpak + Flathub bootstrap + Flatseal | – | – | – | – |
| `cfg.sandbox.firejail.enable` | Firejail | – | – | – | – |
| `cfg.compat.nix-ld.enable` | nix-ld loader shim | ✓ | ✓ | ✓ | ✓ |
| `cfg.compat.envfs.enable` | envfs FUSE (`/bin`, `/usr/bin` shebangs) | ✓ | ✓ | – | – |
| `cfg.compat.appimage.enable` | AppImage via binfmt | ✓ | ✓ | – | – |
| `cfg.firmware.enable` | fwupd + `hardware.enableRedistributableFirmware` (GPU/Wi-Fi/BT blobs, CPU microcode) | ✓ | ✓ | ✓ | – |
| `cfg.storage.enable` | weekly fstrim + smartd | ✓ | ✓ | ✓ | – |
| `cfg.bluetooth.enable` | bluez (battery reporting, auto-enable); blueman applet + GUI via home (gated on `cfg.desktop`); BlueVein dual-boot key-sync systemd service rides this switch | ✓ | ✓ | – | – |
| `cfg.printing.enable` | CUPS + Avahi mDNS + SANE (scanner/lp groups) | ✓ | ✓ | – | – |
| `cfg.geolocation.enable` | geoclue2 (night light, auto timezone) | ✓ | ✓ | – | – |
| `cfg.tailscale.enable` | tailscaled (mesh client; `tailscale up` once per host) | ✓ | ✓ | ✓ | – |
| `cfg.syncthing.enable` | syncthing as the main user (Web UI on 127.0.0.1:8384) | ✓ | ✓ | ✓ | – |
| `cfg.hardening.enable` | kernel/sysctl baseline (kptr/dmesg/bpf/ptrace/redirects/protected_*) + `security.sudo.execWheelOnly` — server-oriented, not for dev hosts | – | – | ✓ | – |
| `cfg.fail2ban.enable` | fail2ban — upstream attaches its sshd jail when `cfg.ssh.enable`, reads the journal, nftables banaction; escalating bantime | – | – | ✓ | – |
| `cfg.monitoring.nodeExporter.enable` | Prometheus node exporter (port 9100, firewall stays closed — scrape over Tailscale) — dormant | – | – | – | – |
| `cfg.monitoring.netdata.enable` | Netdata real-time dashboard (port 19999, firewall stays closed) — dormant | – | – | – | – |
| `cfg.monitoring.uptime-kuma.enable` | Uptime Kuma (localhost:3001; built-in notifiers cover ntfy/healthchecks-style push) — dormant | – | – | – | – |
| `cfg.power.powerProfiles.enable` / `.tlp.enable` / `.auto-cpufreq.enable` | the three power governors — mutually exclusive (assertion; upstream also asserts ppd vs the others; GNOME hosts mkDefault ppd on) — dormant | – | – | – | – |
| `cfg.power.thermald.enable` | Intel thermal management daemon — dormant | – | – | – | – |
| `cfg.fprintd.enable` | fprintd fingerprint login — PAM picks it up automatically (`fprintAuth` defaults to the daemon switch; enroll with `fprintd-enroll`) — dormant | – | – | – | – |
| `cfg.ratbagd.enable` | ratbagd (gaming-mouse daemon) + piper GUI — upstream renamed `services.ratbag` → `services.ratbagd` — dormant | – | – | – | – |
| `cfg.openrazer.enable` | OpenRazer daemon (user service; main user wired into its device group) — dormant | – | – | – | – |
| `cfg.opentabletdriver.enable` | OpenTabletDriver (udev rules + user service; upstream blacklists the conflicting wacom/hid-uclogic kernel modules) — dormant | – | – | – | – |
| `cfg.input-remapper.enable` | input-remapper daemon + GTK GUI (upstream keeps udev hotplug rules off by default) — dormant | – | – | – | – |
| `cfg.keyboard.qmk.enable` / `.zsa.enable` | keyboard flashing udev rules (QMK: Keychron via `.keychronSupport`; ZSA: ErgoDox EZ/Planck EZ/Moonlander) — dormant | – | – | – | – |
| `cfg.usbmuxd.enable` | usbmuxd + libimobiledevice CLI (iPhone/iPad USB pairing, tethering) — dormant | – | – | – | – |
| `cfg.sunshine.enable` | Sunshine game-stream host (user service on graphical-session.target, avahi discovery, uinput; LAN ports opened via mkDefault — override per host) — dormant | – | – | – | – |
| `cfg.secrets.enable` | sops-nix defaults (age via SSH host key, `secrets/secrets.yaml`); needs the master age identity set up first (see `.sops.yaml`) | – | – | – | – |
| `cfg.updates.enable` | scheduled flake-aware auto-updates (`system.autoUpgrade` pulls the flake at `cfg.nh.flakeDir`) — dormant | – | – | – | – |
| `cfg.boot.secureBoot.enable` | UKIs via lanzaboote: signed UKI per generation in `ESP/EFI/Linux`, discovered by the signed systemd-boot lzbt installs (firmware Secure Boot optional — off works); boot menu capped at 5 generations (4 with measuredBoot) so non-NixOS entries (Windows auto-listed) stay easy to reach; ESP at `/efi` | ✓ | ✓ | ✓ | – |
| `cfg.attic.enable` | attic binary-cache server (`services.atticd`) — dormant, needs a sops secret first | – | – | – | – |

The `deadlock-mod-manager` home module rides `cfg.gaming.enable` (desktop only) and installs `pkgs.unstable.deadlock-mod-manager-cef`. On Wayland (Hyprland) ensure XWayland is available. Without Cachix, Nix builds the app from source.

### Disk layouts (per-host `hardware-configuration.nix`)

Disk layout lives in each host's generated `hardware-configuration.nix` (LUKS-on-Btrfs,
ESP: 1G vfat mounted at `/efi`); `scripts/nixos-disk` creates it on disk. Btrfs
maintenance is the `cfg.storage.btrfsMaintenance` switch (`modules/nixos/maintenance/btrfs.nix`).

| Host | Layout |
|---|---|
| `desktop` | Single `cryptroot` (100% disk) → Btrfs subvolumes `@`, `@home`, `@snapshots`, `@log`, `@nix` |
| `laptop` | Single `cryptroot` (100% disk) → same subvolumes; swapfile on `@root` for hibernation |
| `server` | `cryptroot` (100G) → root subvolumes; `cryptdata` (rest) → Btrfs subvolumes `docker`, `containers`, `syncthing`, `backups`, `libvirt` mounted under `/var/lib` |

### System feature switches (continued)

| Option | Type, default | Effect |
|---|---|---|
| `cfg.storage.btrfsMaintenance.enable` | bool, **off** | weekly scrub + monthly balance (`-dusage=50` on `/`) — Btrfs hosts flip it |
| `cfg.storage.btrfsMaintenance.light` | bool, **off** | lighter schedule for portables: monthly scrub, no balance timer |

### Sub-options (set per host when needed)

| Option | Type, default | Purpose |
|---|---|---|
| `cfg.networking.firewall.allowedTCPPorts` / `.allowedUDPPorts` | listOf port, `[]` | per-host firewall openings |
| `cfg.ssh.port` | port, `22` | SSH listen port |
| `cfg.ssh.authorizedKeys` | listOf str, `[]` | keys for the main user — **required on a fresh keys-only host** |
| `cfg.fail2ban.ignoreIP` | listOf str, `[]` | IPs/CIDRs fail2ban never bans (upstream whitelists loopback already) |
| `cfg.networking.wifi.powersave.enable` / `.macRandomization.enable` | bool, off (ride `cfg.networking.networkManager.enable`) | Wi-Fi power saving · stable per-network random MAC (scanning randomized upstream already) |
| `cfg.graphics.enable32Bit` | bool (mkEnableOption → off; `gaming` mkDefaults it on) | 32-bit GL for Steam |
| `cfg.ollama.rocmGfx` | nullOr str, `null` | AMD GFX override (e.g. `"10.3.0"`); null = stock ollama |
| `cfg.boot.plymouth.theme` | str, `tribar` | Plymouth theme name |
| `cfg.power.lidSwitch` | nullOr enum (logind.conf(5) actions: ignore/poweroff/reboot/halt/kexec/suspend/hibernate/hybrid-sleep/suspend-then-hibernate/lock), `null` | `HandleLidSwitch` override — null = upstream default (suspend). 26.11 name: `services.logind.settings.Login.HandleLidSwitch` (`extraConfig` removed) |
| `cfg.compat.nix-ld.libraries` | listOf package, `[]` | libs for non-Nix binaries |
| `cfg.backup.restic.jobs` | attrsOf anything, `{}` | assigned to `services.restic.backups` (26.11-verified fields); credentials via `config.sops.secrets.<name>.path`. No enable switch: empty job sets generate no units, so defining jobs is opting in |
| `cfg.backup.borg.jobs` | attrsOf anything, `{}` | assigned to `services.borgbackup.jobs`; secrets via `passCommand`/`environment` referencing sops files, never values |
| `cfg.user.initialPassword` | nullOr str, `"cat"` | first-deploy password — locked account without it (see PLAN Phase 2) |
| `cfg.updates.dates` / `.operation` / `.allowReboot` | str, `04:40` · enum `switch|boot`, `switch` · bool, off | timer schedule · switch vs stage-for-reboot · reboot consent |
| `cfg.boot.secureBoot.autoKeys.enable` / `.measuredBoot.enable` | bool, off | auto-generate + auto-enroll the sbctl key bundle into firmware NVRAM · systemd-pcrlock PCR policy (caps boot generations at 4) |
| `cfg.attic.port` / `.environmentFile` / `.settings` | port, `8080` · nullOr path, `null` (required when enabled) · attrs, `{}` | listen port (firewall-opened) · sops-decrypted env file — `config.sops.secrets.<name>.path`, never a value · settings.toml passthrough |

## Desktop session

One DE per host — an assertion makes two enabled DEs fail evaluation. DE modules set
`cfg.desktop.enable` themselves (fonts, portals, dconf, xdg base) and `mkDefault` graphics/audio.

| Option | Turns on | desktop | laptop | server | wsl |
|---|---|:---:|:---:|:---:|:---:|
| `cfg.desktop.gnome.enable` | GNOME (GDM) | – | ✓ | – | – |
| `cfg.desktop.hyprland.enable` | Hyprland via uwsm (+ PAM hyprlock + the UWSM wayland-session entry for display managers); config = vendored `hyprland.lua` + rofi, not generated | ✓ | – | – | – |
| `cfg.desktop.plasma.enable` | KDE Plasma 6 (SDDM) | – | – | – | – |

## Home options (`cfg.home.*`)

Declared in `modules/nixos/home-options.nix`; home modules gate on them via
`cfg`. Default **true** except where noted. Modules with no option ride
system switches: `brave`/`vscode`/`desktop-apps`/`theming`/`mpv` on
`cfg.desktop.enable`, `gaming` on `cfg.gaming.enable`, `kdeconnect` on
`cfg.kdeconnect.enable`, `gnome`/`plasma`/`hyprland/` on their DE switch,
`syncthing-tray` on `cfg.syncthing.enable` + `cfg.desktop.enable`, `palette`
on `cfg.desktop.enable` + `cfg.home.theming.enable` + a wallpaper set.

| Option | Type, default | Effect |
|---|---|---|
| `cfg.home.shell.enable` | bool, on | zsh + catlinux theme + fzf/lsd/btop/bat/zoxide/atuin/yazi/lazygit/tealdeer + yt-dlp/ffmpeg/ncdu/duf/nix-tree/nix-prefetch-git utilities |
| `cfg.home.git.enable` | bool, on | git + delta + lfs, `init.defaultBranch = main` |
| `cfg.home.git.name` / `.email` | nullOr str, `null` (`hosts/common.nix` seeds the fleet identity) | git identity (null = unset) |
| `cfg.home.terminal.enable` | bool, on | kitty |
| `cfg.home.neovim.enable` | bool, on | neovim as default editor, vi/vim aliases |
| `cfg.home.xdg.enable` | bool, on | XDG dirs + mime defaults |
| `cfg.home.tools.enable` | bool, on | `home-manager` CLI in user env |
| `cfg.home.direnv.enable` | bool, on | direnv + nix-direnv (`core/nix.nix` keeps dev-shell deps GC-safe) |
| `cfg.home.nix-index.enable` | bool, on | nix-index (command-not-found) + comma (`run nix-index` once) |
| `cfg.home.gpg.enable` | bool, on | gpg + gpg-agent with ssh-agent support |
| `cfg.home.ssh.enable` | bool, on | ssh client: agent keys, connection multiplexing |
| `cfg.home.password-store.enable` | bool, on | pass (`pass init <gpg-id>` on first use) |
| `cfg.home.tmux.enable` | bool, **off** | tmux — ssh-serving hosts flip it (server does) |
| `cfg.home.obs.enable` | bool, **off** | OBS Studio screen recording (needs a desktop session) |
| `cfg.home.vscode.enable` | bool, on | VS Code + profile extensions (needs a desktop session) |
| `cfg.home.desktopApps.enable` | bool, on | nemo-with-extensions, gparted (needs a desktop session; Pinta is split out) |
| `cfg.home.brave.enable` | bool, on | Brave browser (needs a desktop session) |
| `cfg.home.mpv.enable` | bool, on | mpv media player (needs a desktop session) |
| `cfg.home.pinta.enable` | bool, on | Pinta image editor (split from desktopApps — pulls dotnet) |
| `cfg.home.yt-dlp.enable` | bool, on | yt-dlp in the CLI bundle (pulls the deno runtime) |
| `cfg.home.prefetchTools.enable` | bool, on | nix-prefetch-git/-github (pulls the nix-*-dev closure) |
| `cfg.home.theming.enable` | bool, **off** | runtime wallpaper theming: matugen extracts a Material-You palette from the running wallpaper into `~/.cache/theming/` (bar, kitty, mako, rofi, hyprlock; gtk css + the kvantum theme render straight into `~/.config`), the quickshell background switcher (`SUPER+SHIFT+W` on Hyprland) picks from `~/Pictures/Wallpapers/`, `wallswitch <image> [<width>x<height>] [<w>x<h>+<x>+<y>]` is the CLI and trims the running copy via `walltrim <input> <output> [<width>x<height>] [<w>x<h>+<x>+<y>]` (explicit crop region, else centered to the monitor aspect ratio, resolution preserved; target defaults to the focused monitor); the switchers open a full-screen interactive crop editor when applying mismatched proportions (and on each tile/card's trim button), saving chosen crops in `~/.local/state/theming/crops.json` so later clicks apply without reopening it (trimmed output cached in `~/.cache/theming/trim/`); `wallhaven-get <url> [apply|download] [<width>x<height>] [<w>x<h>+<x>+<y>]` saves Wallhaven images to `~/Pictures/Wallpapers/` with their top tags in the filename, all tags in XMP Subject metadata and purity in XMP Label; the quickshell background switcher searches tags and can filter/blur NSFW, and the command center has a search/filter browser over the same helper (NSFW searches require a key saved from its API-key panel to `~/.config/wallhaven/api-key`). Generated files are outside HM management. Works on any desktop (GNOME/Hyprland/Plasma) — GNOME manages wallpaper natively, theming recolors GTK/Qt. |
| `cfg.home.theming.wallpapers` | listOf path, `[]` | shipped collection installed to `~/Pictures/Wallpapers/` (store symlinks; picking one copies it) |
| `cfg.home.theming.wallpaper` | nullOr path, `null` | install-time default wallpaper — seeds `~/.local/state/theming/current` exactly once (the state copy is authoritative afterwards; deleting it re-seeds); on Hyprland it also gates hyprpaper (which always loads the state file), elsewhere it only feeds the palette. Requires `theming.enable`. |
| `cfg.home.hyprland.lock` | bool, on | hypridle + hyprlock screen-lock stack (idle auto-lock, SUPER+L, sleep lock); one toggle for the pair — hypridle's `lock_cmd` invokes hyprlock. Off also drops brightnessctl. Hyprland-only. Passwordless accounts (the installer's live `nixos` user) must turn this off: nothing unlocks hyprlock against an empty shadow hash. |

Bundles can be dropped per host — the installer ISO turns off `vscode`,
`mpv`, `pinta`, `yt-dlp`, `prefetchTools` (and `hyprland.lock`, below).

## Per-host values

`cfg.locale.*`/`cfg.home.git.*` are fleet defaults; `cfg.user.*`/
`cfg.repo.remote` are fleet defaults in `hosts/common.nix` (`mkDefault`),
overridable per host. `scripts/nixos-copy-repo` reads them via `nix eval`.

| | desktop | laptop | server | wsl |
|---|---|---|---|---|
| `cfg.user.name` | `cat` | `cat` | `cat` | `cat` |
| `cfg.locale.*` | defaults | defaults | defaults | defaults |
| `cfg.storage.btrfsMaintenance.enable` / `.light` | ✓ | ✓ (light) | ✓ | – |
| `cfg.nh.flakeDir` | `/home/cat/github/nixos` | `/home/cat/github/nixos` | `/home/cat/github/nixos` | `/home/cat/nixos` (WSL-specific) |
| `cfg.repo.remote` | `git@github.com:catlinux-utils/nixos-new.git` | same | same | same |
| `cfg.home.git.name` | `cat` | `cat` | `cat` | `cat` |
| `cfg.home.theming.wallpaper` | `wallpapers/dusk.png` (install-time default) | `wallpapers/dusk.png` (palette seed) | – | – |
| `cfg.home.hyprland.lock` | ✓ | – | – | – |
| `cfg.home.theming.enable` | ✓ | ✓ | – | – |
| `cfg.home.theming.wallpapers` | `wallpapers/` (dusk, dawn, moss, ember) | `wallpapers/` (dusk, dawn, moss, ember) | – | – |

`cfg.home.git.email` is `88453875+PolskiKocurek@users.noreply.github.com` for the whole fleet (the
legacy flake's commit identity).

The installer ISO (not in the matrix) turns `cfg.home.hyprland.lock` off: the live `nixos`
user's empty password can't unlock hyprlock, so a locked live session would be unrecoverable.
