import QtQuick

// Misc: spend points on parent-given videos/games/time. Unlocking is a
// request to the parent agent — the shell never grants it by itself.
Item {
    id: root
    property string requested: ""

    implicitHeight: col.implicitHeight
    Column {
        id: col
        width: parent.width
        spacing: 14

        Row {
            width: parent.width
            Text { width: parent.width - 140; text: "Misc"
                   font.family: Theme.fontFamily; font.pixelSize: 26
                   font.weight: Font.Bold; color: Theme.text }
            Rectangle {
                width: 140; height: 34; radius: 17; color: Theme.accentSoft
                Text { anchors.centerIn: parent
                       text: State.data.points + " points"
                       font.family: Theme.fontFamily; font.pixelSize: 14
                       font.weight: Font.Bold; color: Theme.accent }
            }
        }
        Text { text: "Points you earned unlock these. A parent approves each one."
               font.family: Theme.fontFamily; font.pixelSize: 13; color: Theme.textSecondary }
        Text {
            visible: root.requested !== ""
            text: "Asked your parent about: " + root.requested
            font.family: Theme.fontFamily; font.pixelSize: 13; color: Theme.accent
        }

        Repeater {
            model: State.data.unlocks
            delegate: Card {
                required property var modelData
                width: parent.width
                Row {
                    width: parent.width; spacing: 12
                    Rectangle {
                        width: 42; height: 42; radius: 12; color: Theme.accentSoft
                        Text { anchors.centerIn: parent
                               text: modelData.kind === "video" ? "▶"
                                   : modelData.kind === "game" ? "✦" : "◷"
                               font.pixelSize: 18; color: Theme.accent }
                    }
                    Column {
                        width: parent.width - 210; spacing: 2
                        anchors.verticalCenter: parent.verticalCenter
                        Text { text: modelData.title; font.family: Theme.fontFamily
                               font.pixelSize: 15; font.weight: Font.DemiBold
                               color: Theme.text; wrapMode: Text.Wrap }
                        Text { text: modelData.cost + " points"
                               font.family: Theme.fontFamily; font.pixelSize: 12
                               color: Theme.textSecondary }
                    }
                    Rectangle {
                        width: 120; height: 32; radius: 16
                        anchors.verticalCenter: parent.verticalCenter
                        color: modelData.unlocked ? Theme.surfaceMuted
                             : State.data.points >= modelData.cost ? Theme.accent
                             : Theme.surfaceHover
                        Text {
                            anchors.centerIn: parent
                            text: modelData.unlocked ? "Unlocked ✓"
                                : State.data.points >= modelData.cost ? "Ask to unlock"
                                : "Need " + (modelData.cost - State.data.points) + " more"
                            font.family: Theme.fontFamily; font.pixelSize: 12
                            font.weight: Font.DemiBold
                            color: (!modelData.unlocked
                                    && State.data.points >= modelData.cost)
                                   ? Theme.onAccent : Theme.textSecondary
                        }
                        MouseArea {
                            anchors.fill: parent
                            enabled: !modelData.unlocked
                                     && State.data.points >= modelData.cost
                            onClicked: {
                                root.requested = modelData.title;
                                // Parent agent owns approval + point deduction.
                                State.run(["feather-agent", "request-unlock",
                                           modelData.title]);
                            }
                        }
                    }
                }
            }
        }
    }
}
