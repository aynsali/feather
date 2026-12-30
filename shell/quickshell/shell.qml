import QtQuick
import Quickshell
import Quickshell.Io
import "modules"

// Feather shell — Quickshell (trixie-backports) on Sway 1.10 (Debian 13).
// Install as ~/.config/quickshell/feather/ and start: quickshell -c feather
// IPC: qs -c feather ipc call feather toggleLauncher | toggleMenu |
//      showWorkspace <dashboard|ilm|build|misc> | reloadState | setDark <true|false>
ShellRoot {
    Rail { id: rail }
    TopBar { id: topBar }
    SurfaceWindow { id: surface }
    Launcher { id: launcher }
    EdgeOsd { id: edgeOsd }

    IpcHandler {
        target: "feather"
        function toggleLauncher(): void { launcher.toggle(); }
        function toggleMenu(): void { rail.toggleMenu(); }
        function showWorkspace(name: string): void { State.goWorkspace(name); }
        function hideSurface(): void { State.surfaceVisible = false; }
        function reloadState(): void { State.reload(); }
        function setDark(dark: bool): void { Theme.dark = dark; }
    }
}
