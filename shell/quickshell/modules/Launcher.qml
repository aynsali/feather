import QtQuick
import Quickshell
import Quickshell.Wayland

// Bottom Search launcher. Collapsed: a small Search pill floating above
// the bottom edge. Open: it grows flush with the bottom edge (no gap,
// square bottom corners, rounded top) — one piece growing, not a popup.
// Type to filter apps; start with ">" for commands.
PanelWindow {
    id: win
    property bool open: false
    property string query: ""

    function toggle() {
        open = !open;
        if (open) searchInput.forceActiveFocus();
        else { query = ""; searchInput.text = ""; }
    }
    function close() { if (open) toggle(); }

    readonly property var apps: [
        { name: "Dashboard", detail: "Points, quests, screen time", ws: "dashboard", cmd: "" },
        { name: "Ilm — Learn", detail: "Subjects and chapters", ws: "ilm", cmd: "feather-learn" },
        { name: "Build — Code", detail: "Python, Linux, Arduino", ws: "build", cmd: "feather-code" },
        { name: "Misc — Unlocks", detail: "Spend your points", ws: "misc", cmd: "" },
        { name: "Browser", detail: "Allowed websites only", ws: "ilm", cmd: "firefox-esr" },
        { name: "Files", detail: "Your folders", ws: "misc", cmd: "pcmanfm" },
        { name: "Terminal", detail: "For Linux missions", ws: "build", cmd: "foot" }
    ]
    readonly property var commands: [
        { name: "> lock", detail: "Lock the screen", argv: ["swaymsg", "exec", "swaylock -f -c 0b3d2e"] },
        { name: "> dark", detail: "Dark appearance", argv: [] },
        { name: "> light", detail: "Light appearance", argv: [] },
        { name: "> sleep", detail: "Sleep", argv: ["systemctl", "suspend"] },
        { name: "> reload state", detail: "Re-read points and quests", argv: [] }
    ]

    function filtered() {
        var q = query.trim().toLowerCase();
        var list = q.indexOf(">") === 0 ? commands : apps;
        if (q === "" || q === ">") return list;
        var needle = q.replace(/^>\s*/, "");
        var out = [];
        for (var i = 0; i < list.length; i++)
            if (list[i].name.toLowerCase().indexOf(needle) >= 0
                || list[i].detail.toLowerCase().indexOf(needle) >= 0)
                out.push(list[i]);
        return out;
    }

    function activate(item) {
        if (item.argv !== undefined) {
            if (item.name === "> dark") Theme.dark = true;
            else if (item.name === "> light") Theme.dark = false;
            else if (item.name === "> reload state") State.reload();
            else if (item.argv.length > 0) State.run(item.argv);
        } else if (item.cmd === "") {
            State.goWorkspace(item.ws);
        } else {
            State.launch(item.name, item.ws, ["swaymsg", "exec", item.cmd]);
        }
        close();
    }

    color: "transparent"
    exclusiveZone: 0
    anchors { left: true; right: true; bottom: true }
    margins { left: Theme.railWidth }
    implicitHeight: open ? 460 : 52
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive
                                      : WlrKeyboardFocus.None
    WlrLayershell.namespace: "feather-launcher"
    Behavior on implicitHeight {
        NumberAnimation { duration: Theme.animMs; easing.type: Easing.OutCubic }
    }

    Rectangle {
        id: panel
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        // Flush with the bottom edge when open; floating pill when closed.
        anchors.bottomMargin: win.open ? 0 : 10
        width: win.open ? Math.min(632, parent.width - 32) : 320
        height: win.open ? parent.height : 40
        radius: win.open ? 20 : 20
        color: Theme.surface
        border.width: 1
        border.color: Theme.separator
        clip: true
        Behavior on width { NumberAnimation { duration: Theme.animMs; easing.type: Easing.OutCubic } }

        // Square off the bottom corners when flush (cover the rounding)
        Rectangle {
            visible: win.open
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: 20; color: Theme.surface
        }

        Column {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 10

            Row {
                width: parent.width; spacing: 8
                Text { text: "⌕"; font.pixelSize: 17; color: Theme.textSecondary
                       anchors.verticalCenter: parent.verticalCenter }
                TextInput {
                    id: searchInput
                    width: parent.width - 30
                    anchors.verticalCenter: parent.verticalCenter
                    font.family: Theme.fontFamily; font.pixelSize: 15
                    color: Theme.text
                    onTextChanged: win.query = text
                    onAccepted: {
                        var list = win.filtered();
                        if (list.length > 0) win.activate(list[0]);
                    }
                    Keys.onEscapePressed: win.close()
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: searchInput.text === ""
                        text: "Search apps, or > for commands"
                        font.family: Theme.fontFamily; font.pixelSize: 14
                        color: Theme.textSecondary
                    }
                }
            }

            Rectangle {
                visible: win.open
                width: parent.width; height: 1; color: Theme.separator
            }

            Repeater {
                model: win.open ? win.filtered() : []
                delegate: Rectangle {
                    required property var modelData
                    width: parent.width; height: 48; radius: Theme.radiusSmall
                    color: rowHover.containsMouse ? Theme.surfaceHover : "transparent"
                    Column {
                        anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                        anchors.leftMargin: 12; spacing: 1
                        Text { text: modelData.name; font.family: Theme.fontFamily
                               font.pixelSize: 14; font.weight: Font.DemiBold; color: Theme.text }
                        Text { text: modelData.detail; font.family: Theme.fontFamily
                               font.pixelSize: 12; color: Theme.textSecondary }
                    }
                    MouseArea {
                        id: rowHover; anchors.fill: parent; hoverEnabled: true
                        onClicked: win.activate(modelData)
                    }
                }
            }

            Text {
                visible: win.open && win.filtered().length === 0
                text: "Nothing found. Try “learn”, “code”, or “> lock”."
                font.family: Theme.fontFamily; font.pixelSize: 13
                color: Theme.textSecondary
            }
        }

        // Collapsed pill: whole surface is the button
        MouseArea {
            anchors.fill: parent
            enabled: !win.open
            onClicked: win.toggle()
        }
    }
}
