//@ pragma UseQApplication

import Quickshell
import Quickshell.Io
import "bar"
import "cc"

ShellRoot {
    Bar { }

    CommandCenter { }

    KeybindsMenu { }

    WallhavenMenu { }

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

    }

}
