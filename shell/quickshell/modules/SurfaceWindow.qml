import QtQuick
import Quickshell
import Quickshell.Wayland

// Dashboard / Ilm / Build / Misc content surface. One layer-shell window,
// content swaps with the workspace; ✕ hides it so the app underneath (or
// the wallpaper) owns the workspace. Rail click brings it back.
PanelWindow {
    id: win
    visible: State.surfaceVisible
    color: "transparent"
    exclusiveZone: -1
    anchors { left: true; right: true; top: true; bottom: true }
    margins { left: Theme.railWidth + 14; right: 14; top: Theme.topBarHeight + 12; bottom: 56 }
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    WlrLayershell.namespace: "feather-surface"

    Rectangle {
        anchors.fill: parent
        radius: 20
        color: Theme.bg
        border.width: 1
        border.color: Theme.separator
        opacity: 0.98

        // Close = hide surface, stay on this workspace
        Rectangle {
            anchors { right: parent.right; top: parent.top }
            anchors.margins: 14
            width: 28; height: 28; radius: 14; z: 2
            color: closeHover.containsMouse ? Theme.surfaceHover : Theme.surfaceMuted
            Text { anchors.centerIn: parent; text: "✕"; font.pixelSize: 12; color: Theme.text }
            MouseArea {
                id: closeHover; anchors.fill: parent; hoverEnabled: true
                onClicked: State.surfaceVisible = false
            }
        }

        Flickable {
            anchors.fill: parent
            anchors.margins: 26
            contentWidth: width
            contentHeight: page.implicitHeight
            clip: true

            Item {
                id: page
                width: parent.width
                implicitHeight: State.currentWorkspace === "ilm" ? ilm.implicitHeight
                              : State.currentWorkspace === "build" ? build.implicitHeight
                              : State.currentWorkspace === "misc" ? misc.implicitHeight
                              : dashboard.implicitHeight
                Dashboard {
                    id: dashboard
                    width: parent.width
                    visible: State.currentWorkspace === "dashboard"
                }
                Ilm {
                    id: ilm
                    width: parent.width
                    visible: State.currentWorkspace === "ilm"
                }
                Build {
                    id: build
                    width: parent.width
                    visible: State.currentWorkspace === "build"
                }
                Misc {
                    id: misc
                    width: parent.width
                    visible: State.currentWorkspace === "misc"
                }
            }
        }
    }
}
