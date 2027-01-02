# TODO

Actionable now only. Roadmap/decisions: [PLAN.md](PLAN.md).

- [ ] Phase 7 key setup: generate master age identity
      (`age-keygen -o ~/.config/sops/age/keys.txt`), back up **off-repo**,
      replace placeholder recipient in `.sops.yaml` with its public key
- [ ] Desktop: after first deploy, launch Deadlock Mod Manager and point it at the
      Steam Deadlock install directory (on Wayland/Hyprland ensure XWayland is
      available). Without Cachix, Nix builds the Rust + CEF app from source on
      first deploy.
- [ ] Per host (Phase 2): real `hardware-configuration.nix` from
      `nixos-generate-config`; real nixos-hardware model modules for
      `laptop`/`server` (desktop done)
- [ ] Confirm identity values in `hosts/*/default.nix`: username `cat`,
      locale `Europe/Warsaw` / `pl_PL.UTF-8` / `pl` keyboard, git email
- [ ] Clone repo onto other machines at `~/github/nixos` (`cfg.nh.flakeDir`)
- [ ] First deploy per host: set `cfg.user.initialPassword` first (locked
      account otherwise), then `nh os switch --dry` → `nh os test` → `nh os switch`
- [ ] After desktop's first deploy: verify theming flow — login seeds
      `~/.local/state/theming/current`, palette recolors bar/mako/kitty/gtk/rofi/
      hyprlock, background switcher (`SUPER+SHIFT+W`) rethemes live, reboot
      restores pick
- [ ] Installer ISO: write to USB, one real install (built + VM-tested already)
- [ ] `cfg.boot.secureBoot.*` live everywhere but wsl — first real boot per
      host still pending (autoKeys/enroll on hardware)
