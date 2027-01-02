//@ pragma UseQApplication

import Quickshell
import Quickshell.Io
import "core"
import "bar"
import "overlays/command-center"
import "overlays/keybinds"
import "overlays/wallhaven"
import "overlays/wallpaper"

ShellRoot {
    Bar { }

    CommandCenter { }

    KeybindsOverlay { }

    WallhavenOverlay { }

    WallpaperOverlay { }

    IpcHandler {
        target: "shell"

        function toggleIdle(): void {
            AppState.idleInhibited = !AppState.idleInhibited;
        }

        function toggleBinds(): void {
            AppState.toggleBinds();
        }

        function toggleWallhaven(): void {
            AppState.toggleWallhaven();
        }

        function toggleBackground(): void {
            AppState.toggleBackground();
        }

    }

}
