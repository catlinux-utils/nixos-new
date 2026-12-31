---
name: add-home-module
description: Create or edit a Home Manager feature module in modules/home/ of this flake. Use whenever the user asks for user-level configuration (shell tools, git, browser, editor, direnv, vscode, gpg, theming), or says "add a home module" / "add HM config" / "configure <tool> for my user". Also covers declaring the module's options in modules/nixos/home-options.nix.
---

# Add a Home Manager feature module

Drop-in file in `modules/home/<category>/` (apps/, cli/, desktop/, keys/,
theming/; standalone at root) — auto-imported. Home modules are **option-less**:
they read host switches via `osConfig`.

1. **Options first, in `modules/nixos/home-options.nix`** (never in the module):
   `cfg.home.<feature>.*`; `enable` defaults `true` (opt-in features `false`).
2. **Module**: `config = lib.mkIf osConfig.cfg.home.<feature>.enable { ... };`
   No `options` block. If it rides an existing system feature, gate on that
   switch instead (e.g. `osConfig.cfg.desktop.hyprland.enable`).
   Examples: `modules/home/cli/git.nix`, `modules/home/cli/zsh.nix`,
   `modules/home/desktop/hyprland/` (folder: no `default.nix`, one writer
   per settings key).
3. Prefer `programs.*` options over raw file takeovers; never force-overwrite
   user files (`backupFileExtension = "backup"` is the safety net).
4. Bleeding-edge only via `pkgs.unstable.<pkg>` (works via `useGlobalPkgs`).
5. Host wiring: default-true needs nothing; opt-in flipped in host file.
6. Docs: options → `docs/OPTIONS.md`; use `sync-docs`.
7. Validate: `nix-validate` skill (actually run `nix flake check`).
