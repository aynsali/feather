import QtQuick
import Quickshell
import Quickshell.Wayland

// Right-edge hover OSD: a 6px invisible strip; hovering (or scrolling on
// it) reveals a 30x150 pill with volume + brightness. Scroll = adjust.
PanelWindow {
    id: win
    property bool shown: false
    property real volume: 0.5
    property real brightness: 0.7

    color: "transparent"
    exclusiveZone: 0
    anchors { right: true; top: true; bottom: true }
    implicitWidth: shown ? 44 : 8
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "feather-edge-osd"
    Behavior on implicitWidth {
        NumberAnimation { duration: Theme.animFastMs; easing.type: Easing.OutCubic }
    }

    Timer {
        id: hideTimer; interval: 1600
        onTriggered: win.shown = false
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onEntered: { win.shown = true; hideTimer.stop(); }
        onExited: hideTimer.restart()
        onWheel: function(wheel) {
            win.shown = true;
            hideTimer.restart();
            var step = wheel.angleDelta.y > 0 ? 0.05 : -0.05;
            // Top half = volume, bottom half = brightness
            if (wheel.y < height / 2) {
                win.volume = Math.max(0, Math.min(1, win.volume + step));
                State.run(["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@",
                           Math.round(win.volume * 100) + "%"]);
            } else {
                win.brightness = Math.max(0.05, Math.min(1, win.brightness + step));
                State.run(["brightnessctl", "set",
                           Math.round(win.brightness * 100) + "%"]);
            }
        }
    }

    Rectangle {
        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
        anchors.rightMargin: 7
        width: 30; height: 190; radius: 15
        color: Theme.surface
        border.width: 1; border.color: Theme.separator
        opacity: win.shown ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: Theme.animFastMs } }

        MouseArea {
            anchors.fill: parent; hoverEnabled: true
            onEntered: { win.shown = true; hideTimer.stop(); }
            onExited: hideTimer.restart()
        }
        Column {
            anchors.centerIn: parent
            spacing: 6
            Text { anchors.horizontalCenter: parent.horizontalCenter
                   text: "♪"; font.pixelSize: 13; color: Theme.text }
            FeatherSlider {
                anchors.horizontalCenter: parent.horizontalCenter
                vertical: true
                implicitHeight: 62
                value: win.volume
                onMoved: function(v) {
                    win.volume = v;
                    State.run(["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@",
                               Math.round(v * 100) + "%"]);
                    hideTimer.restart();
                }
            }
            Text { anchors.horizontalCenter: parent.horizontalCenter
                   text: "☀"; font.pixelSize: 13; color: Theme.text }
            FeatherSlider {
                anchors.horizontalCenter: parent.horizontalCenter
                vertical: true
                implicitHeight: 62
                value: win.brightness
                onMoved: function(v) {
                    win.brightness = v;
                    State.run(["brightnessctl", "set",
                               Math.max(5, Math.round(v * 100)) + "%"]);
                    hideTimer.restart();
                }
            }
        }
    }

}
