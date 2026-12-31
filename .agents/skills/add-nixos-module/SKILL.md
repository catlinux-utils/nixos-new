---
name: add-nixos-module
description: Create or edit a system-level NixOS feature module in modules/nixos/ of this flake. Use whenever the user asks to add a system feature, service or toggle (bluetooth, tailscale, firmware, printing, power management), add a system-side cfg.* option, or says "add a module" / "add a nixos module" without specifying home-manager.
---

# Add a NixOS feature module

Drop-in file in `modules/nixos/<category>/` (core/, boot/, desktop/, devices/,
network/, security/, gaming/, services/, maintenance/; standalone at root) —
auto-imported, no import edits. Never name it `default.nix` /
`hardware-configuration.nix`.

```nix
{ lib, config, ... }:
{
  options.cfg.<feature>.enable = lib.mkEnableOption "<description>";
  config = lib.mkIf config.cfg.<feature>.enable { ... };
}
```

- Sub-options under the same path via `lib.mkOption`. Examples:
  `modules/nixos/desktop/pipewire.nix`, `modules/nixos/network/ssh.nix`.
- Feature implies another → set its switch, `lib.mkDefault` if overridable
  (e.g. `modules/nixos/desktop/hyprland.nix` sets `cfg.desktop.enable`).
- Enable nothing by default; hosts flip it in `hosts/<name>/default.nix`.
- Bleeding-edge only via `pkgs.unstable.<pkg>`.
- Verify option names vs pinned 26.11 (see `nix-validate`).
- Docs: new sub-options → `docs/OPTIONS.md`; use `sync-docs`.
- Validate: `nix-validate` skill (actually run `nix flake check` before claiming).
