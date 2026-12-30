import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

// Clean top bar (no clock/calendar up here — clock lives in the rail).
// Hovering grows it into the HUD: Overview / Media / Performance /
// Workspaces, tab follows hover. Leaving collapses it back to one line.
PanelWindow {
    id: win
    property bool hudOpen: false
    property string tab: "overview"
    property real cpu: 0
    property real mem: 0

    color: "transparent"
    exclusiveZone: Theme.topBarHeight
    anchors { left: true; right: true; top: true }
    margins { left: Theme.railWidth }
    implicitHeight: hudOpen ? 320 : Theme.topBarHeight
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "feather-topbar"
    Behavior on implicitHeight {
        NumberAnimation { duration: Theme.animMs; easing.type: Easing.OutCubic }
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.surface
        border.width: 1
        border.color: Theme.separator
        clip: true

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onEntered: win.hudOpen = true
            onExited: win.hudOpen = false
        }

        // --- the clean bar line ---
        Row {
            anchors { left: parent.left; right: parent.right; top: parent.top }
            anchors.leftMargin: 14; anchors.rightMargin: 14
            height: Theme.topBarHeight
            spacing: 8
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Feather"
                font.family: Theme.fontFamily; font.pixelSize: 13
                font.weight: Font.Bold; color: Theme.text
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "·  " + State.currentWorkspace.charAt(0).toUpperCase()
                      + State.currentWorkspace.slice(1)
                font.family: Theme.fontFamily; font.pixelSize: 13
                color: Theme.textSecondary
            }
            Item { width: Math.max(0, parent.width - 380); height: 1 }
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 118; height: 22; radius: 11; color: Theme.accentSoft
                Text { anchors.centerIn: parent
                       text: State.data.points + " points  ·  Lv " + State.data.level
                       font.family: Theme.fontFamily; font.pixelSize: 11
                       font.weight: Font.DemiBold; color: Theme.accent }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: win.hudOpen ? "▴" : "▾"
                font.pixelSize: 11; color: Theme.textSecondary
            }
        }

        // --- HUD ---
        Column {
            anchors { left: parent.left; right: parent.right; top: parent.top }
            anchors.topMargin: Theme.topBarHeight + 6
            anchors.leftMargin: 14; anchors.rightMargin: 14
            spacing: 12
            opacity: win.hudOpen ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Theme.animFastMs } }

            Row {
                spacing: 6
                Repeater {
                    model: [
                        { id: "overview", label: "Overview" },
                        { id: "media", label: "Media" },
                        { id: "performance", label: "Performance" },
                        { id: "workspaces", label: "Workspaces" }
                    ]
                    delegate: Rectangle {
                        required property var modelData
                        width: 118; height: 28; radius: 14
                        color: win.tab === modelData.id ? Theme.accent : Theme.surfaceMuted
                        Text { anchors.centerIn: parent; text: modelData.label
                               font.family: Theme.fontFamily; font.pixelSize: 12
                               font.weight: Font.DemiBold
                               color: win.tab === modelData.id
                                      ? Theme.onAccent : Theme.text }
                        MouseArea {
                            anchors.fill: parent; hoverEnabled: true
                            onEntered: win.tab = modelData.id
                            onClicked: win.tab = modelData.id
                        }
                    }
                }
            }

            // Overview
            Row {
                visible: win.tab === "overview"
                width: parent.width; spacing: 12
                Card {
                    width: (parent.width - 24) / 3; title: "TODAY"
                    Text { text: State.data.screenTime.usedMin + " / "
                                 + State.data.screenTime.limitMin + " min screen time"
                           font.family: Theme.fontFamily; font.pixelSize: 14; color: Theme.text }
                    Text { text: State.data.streakDays + "-day streak"
                           font.family: Theme.fontFamily; font.pixelSize: 13
                           color: Theme.textSecondary }
                }
                Card {
                    width: (parent.width - 24) / 3; title: "UP NEXT"
                    Repeater {
                        model: State.data.upNext
                        delegate: Text {
                            required property var modelData
                            text: "· " + modelData.title
                            font.family: Theme.fontFamily; font.pixelSize: 13; color: Theme.text
                        }
                    }
                }
                Card {
                    width: (parent.width - 24) / 3; title: "QUESTS LEFT"
                    Text {
                        text: {
                            var n = 0;
                            for (var i = 0; i < State.data.quests.length; i++)
                                if (!State.data.quests[i].done) n++;
                            return n + " to finish today";
                        }
                        font.family: Theme.fontFamily; font.pixelSize: 14; color: Theme.text
                    }
                }
            }

            // Media (playerctl; shows controls, never invents a track)
            Card {
                visible: win.tab === "media"
                width: parent.width; title: "MEDIA"
                Text { text: "Nothing playing, or playerctl is not installed."
                       font.family: Theme.fontFamily; font.pixelSize: 13
                       color: Theme.textSecondary }
                Row {
                    spacing: 8
                    Repeater {
                        model: [
                            { label: "⏮", cmd: ["playerctl", "previous"] },
                            { label: "⏯", cmd: ["playerctl", "play-pause"] },
                            { label: "⏭", cmd: ["playerctl", "next"] }
                        ]
                        delegate: Rectangle {
                            required property var modelData
                            width: 52; height: 34; radius: 17; color: Theme.surfaceMuted
                            Text { anchors.centerIn: parent; text: modelData.label
                                   font.pixelSize: 15; color: Theme.text }
                            MouseArea { anchors.fill: parent
                                        onClicked: State.run(modelData.cmd) }
                        }
                    }
                }
            }

            // Performance (honest: sampled from /proc, labelled as such)
            Card {
                visible: win.tab === "performance"
                width: parent.width; title: "PERFORMANCE"
                Text { text: "Memory used: " + Math.round(win.mem * 100) + "%"
                       font.family: Theme.fontFamily; font.pixelSize: 14; color: Theme.text }
                Rectangle {
                    width: parent.width; height: 8; radius: 4; color: Theme.surfaceHover
                    Rectangle { width: parent.width * win.mem; height: parent.height
                                radius: 4; color: Theme.accent }
                }
                Text { text: "Sampled from /proc/meminfo every 5 s while the HUD is open."
                       font.family: Theme.fontFamily; font.pixelSize: 11
                       color: Theme.textSecondary }
            }

            // Workspaces
            Row {
                visible: win.tab === "workspaces"
                width: parent.width; spacing: 12
                Repeater {
                    model: [
                        { id: "dashboard", label: "Dashboard", glyph: "⌂" },
                        { id: "ilm", label: "Ilm", glyph: "✎" },
                        { id: "build", label: "Build", glyph: "</>" },
                        { id: "misc", label: "Misc", glyph: "✦" }
                    ]
                    delegate: Rectangle {
                        required property var modelData
                        width: (parent.width - 36) / 4; height: 110; radius: Theme.radius
                        color: State.currentWorkspace === modelData.id
                               ? Theme.accentSoft : Theme.surfaceMuted
                        border.width: State.currentWorkspace === modelData.id ? 2 : 1
                        border.color: State.currentWorkspace === modelData.id
                                      ? Theme.accent : Theme.separator
                        Column {
                            anchors.centerIn: parent; spacing: 6
                            Text { anchors.horizontalCenter: parent.horizontalCenter
                                   text: modelData.glyph; font.pixelSize: 24; color: Theme.accent }
                            Text { anchors.horizontalCenter: parent.horizontalCenter
                                   text: modelData.label; font.family: Theme.fontFamily
                                   font.pixelSize: 13; font.weight: Font.DemiBold; color: Theme.text }
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: { State.goWorkspace(modelData.id); win.hudOpen = false; }
                        }
                    }
                }
            }
        }
    }

    // /proc/meminfo sampler, only while HUD open (potato-friendly)
    Timer {
        interval: 5000; repeat: true
        running: win.hudOpen && win.tab === "performance"
        triggeredOnStart: true
        onTriggered: if (!memProc.running) memProc.running = true
    }
    Process {
        id: memProc
        command: ["sh", "-c",
            "awk '/MemTotal/{t=$2} /MemAvailable/{a=$2} END{print (t-a)/t}' /proc/meminfo"]
        stdout: StdioCollector {
            onStreamFinished: {
                var v = parseFloat(this.text);
                if (!isNaN(v)) win.mem = Math.max(0, Math.min(1, v));
            }
        }
    }
}
