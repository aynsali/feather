import QtQuick
import Quickshell
import Quickshell.Wayland

// 46px unified left rail. The sidebar menu is NOT a second popup: this
// same layer surface widens 46 -> 430px (one continuous piece, no seam),
// reserving only 46px so the menu overlays the workspace.
// Collapsed, top to bottom: workspace capsule, pinned apps, stacked
// clock, status, menu button, power last.
PanelWindow {
    id: win
    property bool menuOpen: false
    property real volume: 0.5
    property real brightness: 0.7
    property bool wifiOn: true
    property bool bluetoothOn: false
    property string pin: ""
    property string pinStatus: ""
    property string clockH: "--"
    property string clockM: "--"

    function toggleMenu() { menuOpen = !menuOpen; }
    function refreshClock() {
        var d = new Date();
        clockH = ("0" + d.getHours()).slice(-2);
        clockM = ("0" + d.getMinutes()).slice(-2);
    }

    color: "transparent"
    exclusiveZone: Theme.railWidth
    anchors { left: true; top: true; bottom: true }
    implicitWidth: menuOpen ? Theme.menuWidth : Theme.railWidth
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: menuOpen ? WlrKeyboardFocus.OnDemand
                                          : WlrKeyboardFocus.None
    WlrLayershell.namespace: "feather-rail"
    Behavior on implicitWidth {
        NumberAnimation { duration: Theme.animMs; easing.type: Easing.OutCubic }
    }

    Timer { interval: 10000; running: true; repeat: true
            triggeredOnStart: true; onTriggered: win.refreshClock() }

    Rectangle {
        anchors.fill: parent
        color: Theme.surface
        border.width: 1
        border.color: Theme.separator
        clip: true

        // ---------- collapsed rail (always the left 46px) ----------
        Column {
            width: Theme.railWidth
            anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
            anchors.topMargin: 10; anchors.bottomMargin: 10
            spacing: 10

            // Workspace capsule: one pill, active = filled circle
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 36; height: 164; radius: 18; color: Theme.surfaceMuted
                Column {
                    anchors.centerIn: parent; spacing: 4
                    Repeater {
                        model: [
                            { id: "dashboard", glyph: "⌂", label: "Dashboard" },
                            { id: "ilm", glyph: "✎", label: "Ilm" },
                            { id: "build", glyph: "</>", label: "Build" },
                            { id: "misc", glyph: "✦", label: "Misc" }
                        ]
                        delegate: Rectangle {
                            required property var modelData
                            width: 32; height: 36; radius: 16
                            color: State.currentWorkspace === modelData.id
                                   ? Theme.accent : "transparent"
                            Text {
                                anchors.centerIn: parent; text: modelData.glyph
                                font.family: Theme.fontFamily
                                font.pixelSize: modelData.glyph.length > 1 ? 10 : 15
                                font.weight: Font.DemiBold
                                color: State.currentWorkspace === modelData.id
                                       ? Theme.onAccent : Theme.textSecondary
                            }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: { State.goWorkspace(modelData.id);
                                             win.menuOpen = false; }
                            }
                        }
                    }
                }
            }

            // Pinned apps
            Repeater {
                model: [
                    { label: "Learn", glyph: "L", ws: "ilm", cmd: "feather-learn" },
                    { label: "Code", glyph: "C", ws: "build", cmd: "feather-code" },
                    { label: "Browser", glyph: "B", ws: "ilm", cmd: "firefox-esr" },
                    { label: "Files", glyph: "F", ws: "misc", cmd: "pcmanfm" }
                ]
                delegate: Rectangle {
                    required property var modelData
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 34; height: 34; radius: 10
                    color: pinHover.containsMouse ? Theme.surfaceHover : Theme.accentSoft
                    Text { anchors.centerIn: parent; text: modelData.glyph
                           font.family: Theme.fontFamily; font.pixelSize: 14
                           font.weight: Font.Bold; color: Theme.accent }
                    MouseArea {
                        id: pinHover; anchors.fill: parent; hoverEnabled: true
                        onClicked: State.launch(modelData.label, modelData.ws,
                                                ["swaymsg", "exec", modelData.cmd])
                    }
                }
            }

            Item { width: 1; height: Math.max(8, parent.height - 560) }

            // Stacked clock (HH over mm) — the only clock in the shell
            Column {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 0
                Text { anchors.horizontalCenter: parent.horizontalCenter
                       text: win.clockH; font.family: Theme.fontFamily
                       font.pixelSize: 13; font.weight: Font.DemiBold; color: Theme.text }
                Text { anchors.horizontalCenter: parent.horizontalCenter
                       text: win.clockM; font.family: Theme.fontFamily
                       font.pixelSize: 13; color: Theme.textSecondary }
            }

            // Status: wifi / volume / battery dots (tap = open menu)
            Column {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 7
                Repeater {
                    model: [
                        { glyph: "≋", on: win.wifiOn },
                        { glyph: "♪", on: win.volume > 0 },
                        { glyph: "▭", on: true }
                    ]
                    delegate: Text {
                        required property var modelData
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: modelData.glyph; font.pixelSize: 13
                        color: modelData.on ? Theme.text : Theme.textSecondary
                        MouseArea { anchors.fill: parent
                                    onClicked: win.menuOpen = true }
                    }
                }
            }

            // Menu button — the ONLY thing that opens the full menu
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 34; height: 34; radius: 17
                color: win.menuOpen ? Theme.accent : Theme.surfaceMuted
                Text { anchors.centerIn: parent; text: win.menuOpen ? "✕" : "☰"
                       font.pixelSize: 14
                       color: win.menuOpen ? Theme.onAccent : Theme.text }
                MouseArea { anchors.fill: parent; onClicked: win.toggleMenu() }
            }

            // Power, last
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 34; height: 34; radius: 17; color: "transparent"
                Text { anchors.centerIn: parent; text: "⏻"; font.pixelSize: 15
                       color: Theme.danger }
                MouseArea {
                    anchors.fill: parent
                    onClicked: State.run(["swaymsg", "exec",
                        "swaynag -t warning -m 'Lock Feather?' "
                        + "-B 'Lock' 'swaylock -f -c 0b3d2e'"])
                }
            }
        }

        // ---------- expanded menu (same surface, right of the rail) ----------
        Flickable {
            anchors { left: parent.left; right: parent.right
                      top: parent.top; bottom: parent.bottom }
            anchors.leftMargin: Theme.railWidth + 16
            anchors.rightMargin: 16
            anchors.topMargin: 16
            contentWidth: width
            contentHeight: menuColumn.implicitHeight + 32
            clip: true
            opacity: win.menuOpen ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Theme.animFastMs } }

            Column {
                id: menuColumn
                width: parent.width
                spacing: 14

                Text { text: "Feather"; font.family: Theme.fontFamily
                       font.pixelSize: 20; font.weight: Font.Bold; color: Theme.text }
                Text { text: State.data.childName + "  ·  " + State.data.points
                             + " points  ·  Level " + State.data.level
                       font.family: Theme.fontFamily; font.pixelSize: 13
                       color: Theme.textSecondary }

                // Wi-Fi / Bluetooth
                Row {
                    width: parent.width; spacing: 10
                    Repeater {
                        model: [
                            { id: "wifi", label: "Wi-Fi", glyph: "≋" },
                            { id: "bluetooth", label: "Bluetooth", glyph: "ᛒ" }
                        ]
                        delegate: Rectangle {
                            required property var modelData
                            readonly property bool on: modelData.id === "wifi"
                                                       ? win.wifiOn : win.bluetoothOn
                            width: (parent.width - 10) / 2; height: 64
                            radius: Theme.radius
                            color: on ? Theme.accent : Theme.surfaceMuted
                            Column {
                                anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                                anchors.leftMargin: 12; spacing: 2
                                Text { text: modelData.glyph; font.pixelSize: 16
                                       color: on ? Theme.onAccent : Theme.text }
                                Text { text: modelData.label + (on ? "  On" : "  Off")
                                       font.family: Theme.fontFamily; font.pixelSize: 12
                                       font.weight: Font.DemiBold
                                       color: on ? Theme.onAccent : Theme.text }
                            }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    if (modelData.id === "wifi") {
                                        win.wifiOn = !win.wifiOn;
                                        State.run(["nmcli", "radio", "wifi",
                                                   win.wifiOn ? "on" : "off"]);
                                    } else {
                                        win.bluetoothOn = !win.bluetoothOn;
                                        State.run(["bluetoothctl", "power",
                                                   win.bluetoothOn ? "on" : "off"]);
                                    }
                                }
                            }
                        }
                    }
                }
                Text { text: "Joining a new Wi-Fi network is allowed — tap Wi-Fi in Settings or ask a parent for the password."
                       font.family: Theme.fontFamily; font.pixelSize: 11
                       color: Theme.textSecondary; wrapMode: Text.Wrap; width: parent.width }

                // Volume / brightness (click volume icon area in rail mutes
                // via sway key; here sliders set absolute levels)
                Card {
                    width: parent.width; title: "SOUND & SCREEN"
                    Row {
                        width: parent.width; spacing: 10
                        Text { width: 86; text: "Volume"; font.family: Theme.fontFamily
                               font.pixelSize: 13; color: Theme.text
                               anchors.verticalCenter: parent.verticalCenter }
                        FeatherSlider {
                            width: parent.width - 96
                            value: win.volume
                            onMoved: function(v) {
                                win.volume = v;
                                State.run(["wpctl", "set-volume",
                                           "@DEFAULT_AUDIO_SINK@",
                                           Math.round(v * 100) + "%"]);
                            }
                        }
                    }
                    Row {
                        width: parent.width; spacing: 10
                        Text { width: 86; text: "Brightness"; font.family: Theme.fontFamily
                               font.pixelSize: 13; color: Theme.text
                               anchors.verticalCenter: parent.verticalCenter }
                        FeatherSlider {
                            width: parent.width - 96
                            value: win.brightness
                            onMoved: function(v) {
                                win.brightness = v;
                                State.run(["brightnessctl", "set",
                                           Math.max(5, Math.round(v * 100)) + "%"]);
                            }
                        }
                    }
                }

                // Appearance: light/dark on every wallpaper + potato toggle
                Card {
                    width: parent.width; title: "APPEARANCE"
                    Row {
                        spacing: 8
                        Repeater {
                            model: [
                                { label: "Light", dark: false },
                                { label: "Dark", dark: true }
                            ]
                            delegate: Rectangle {
                                required property var modelData
                                width: 110; height: 32; radius: 16
                                color: Theme.dark === modelData.dark
                                       ? Theme.accent : Theme.surfaceMuted
                                Text { anchors.centerIn: parent; text: modelData.label
                                       font.family: Theme.fontFamily; font.pixelSize: 13
                                       font.weight: Font.DemiBold
                                       color: Theme.dark === modelData.dark
                                              ? Theme.onAccent : Theme.text }
                                MouseArea { anchors.fill: parent
                                            onClicked: Theme.dark = modelData.dark }
                            }
                        }
                        Rectangle {
                            width: 130; height: 32; radius: 16
                            color: Theme.animations ? Theme.accentSoft : Theme.surfaceMuted
                            Text { anchors.centerIn: parent
                                   text: Theme.animations ? "Animations on" : "Animations off"
                                   font.family: Theme.fontFamily; font.pixelSize: 12
                                   font.weight: Font.DemiBold; color: Theme.text }
                            MouseArea { anchors.fill: parent
                                        onClicked: Theme.animations = !Theme.animations }
                        }
                    }
                    Text { text: "Wallpaper"; font.family: Theme.fontFamily
                           font.pixelSize: 13; font.weight: Font.DemiBold; color: Theme.text }
                    Row {
                        spacing: 10
                        Repeater {
                            model: Theme.wallpapers
                            delegate: Column {
                                required property var modelData
                                spacing: 4
                                Rectangle {
                                    width: 64; height: 44; radius: 10
                                    color: modelData.swatch
                                    border.width: Theme.wallpaper === modelData.id ? 3 : 1
                                    border.color: Theme.wallpaper === modelData.id
                                                  ? Theme.accent : Theme.separator
                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: {
                                            Theme.wallpaper = modelData.id;
                                            State.run(["swaymsg",
                                                "output * bg " + Quickshell.env("HOME")
                                                + "/.local/share/feather/wallpapers/"
                                                + Theme.wallpaperFile(modelData.id)
                                                + " fill"]);
                                        }
                                    }
                                }
                                Text { anchors.horizontalCenter: parent.horizontalCenter
                                       text: modelData.name; font.family: Theme.fontFamily
                                       font.pixelSize: 10; color: Theme.textSecondary }
                            }
                        }
                    }
                }

                // Parent PIN: entry only. Verification happens in the
                // parent agent, never in QML; the PIN is not stored here.
                Card {
                    width: parent.width; title: "PARENT"
                    Text { text: "Enter parent PIN to open parent settings."
                           font.family: Theme.fontFamily; font.pixelSize: 12
                           color: Theme.textSecondary; wrapMode: Text.Wrap
                           width: parent.width }
                    Row {
                        width: parent.width; spacing: 8
                        Rectangle {
                            width: parent.width - 108; height: 38; radius: 19
                            color: Theme.surfaceMuted
                            border.width: 1; border.color: Theme.separator
                            TextInput {
                                id: pinInput
                                anchors.fill: parent
                                anchors.leftMargin: 16; anchors.rightMargin: 16
                                verticalAlignment: TextInput.AlignVCenter
                                echoMode: TextInput.Password
                                inputMethodHints: Qt.ImhDigitsOnly
                                font.family: Theme.fontFamily; font.pixelSize: 16
                                color: Theme.text
                                onTextChanged: win.pin = text
                                onAccepted: unlockButton.submit()
                            }
                            Text {
                                anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                                anchors.leftMargin: 16
                                visible: pinInput.text === ""
                                text: "PIN"; font.family: Theme.fontFamily
                                font.pixelSize: 14; color: Theme.textSecondary
                            }
                        }
                        Rectangle {
                            id: unlockButton
                            width: 100; height: 38; radius: 19; color: Theme.accent
                            function submit() {
                                if (win.pin.length < 4) {
                                    win.pinStatus = "PIN is at least 4 digits.";
                                    return;
                                }
                                // Handed to the agent over its local socket
                                // helper; QML keeps no copy after sending.
                                State.run(["feather-agent", "parent-unlock"]);
                                win.pinStatus = "Checking with parent agent…";
                                pinInput.text = ""; win.pin = "";
                            }
                            Text { anchors.centerIn: parent; text: "Unlock"
                                   font.family: Theme.fontFamily; font.pixelSize: 13
                                   font.weight: Font.DemiBold; color: Theme.onAccent }
                            MouseArea { anchors.fill: parent
                                        onClicked: unlockButton.submit() }
                        }
                    }
                    Text {
                        visible: win.pinStatus !== ""
                        text: win.pinStatus; font.family: Theme.fontFamily
                        font.pixelSize: 12; color: Theme.textSecondary
                    }
                }

                // Power row
                Row {
                    width: parent.width; spacing: 8
                    Repeater {
                        model: [
                            { label: "Lock", cmd: ["swaymsg", "exec", "swaylock -f -c 0b3d2e"] },
                            { label: "Sleep", cmd: ["systemctl", "suspend"] },
                            { label: "Restart", cmd: ["systemctl", "reboot"] },
                            { label: "Shut down", cmd: ["systemctl", "poweroff"] }
                        ]
                        delegate: Rectangle {
                            required property var modelData
                            width: (parent.width - 24) / 4; height: 36; radius: 18
                            color: modelData.label === "Shut down"
                                   ? Theme.danger : Theme.surfaceMuted
                            Text { anchors.centerIn: parent; text: modelData.label
                                   font.family: Theme.fontFamily; font.pixelSize: 12
                                   font.weight: Font.DemiBold
                                   color: modelData.label === "Shut down"
                                          ? Theme.onAccent : Theme.text }
                            MouseArea { anchors.fill: parent
                                        onClicked: State.run(modelData.cmd) }
                        }
                    }
                }
            }
        }
    }
}
