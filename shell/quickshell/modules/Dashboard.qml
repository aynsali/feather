import QtQuick

// Dashboard: points / streak / level XP / Screen Time / quests / up next.
Item {
    id: root
    readonly property var d: State.data

    implicitHeight: col.implicitHeight
    Column {
        id: col
        width: parent.width
        spacing: 14

        Text {
            text: "Assalamu alaikum, " + root.d.childName
            font.family: Theme.fontFamily
            font.pixelSize: 26
            font.weight: Font.Bold
            color: Theme.text
        }
        Text {
            visible: State.source === "sample"
            text: "Sample data — waiting for ~/.local/share/feather/state.json"
            font.family: Theme.fontFamily
            font.pixelSize: 11
            color: Theme.warning
        }

        Row {
            width: parent.width
            spacing: 12

            Card {
                width: (parent.width - 24) / 3
                title: "POINTS"
                Text { text: root.d.points; font.family: Theme.fontFamily
                       font.pixelSize: 30; font.weight: Font.Bold; color: Theme.accent }
                Text { text: "Spend them in Misc"; font.family: Theme.fontFamily
                       font.pixelSize: 12; color: Theme.textSecondary }
            }
            Card {
                width: (parent.width - 24) / 3
                title: "STREAK"
                Text { text: root.d.streakDays + " days"; font.family: Theme.fontFamily
                       font.pixelSize: 30; font.weight: Font.Bold; color: Theme.text }
                Text { text: "Keep it going today"; font.family: Theme.fontFamily
                       font.pixelSize: 12; color: Theme.textSecondary }
            }
            Card {
                width: (parent.width - 24) / 3
                title: "LEVEL " + root.d.level
                Text { text: root.d.xp + " / " + root.d.xpNext + " XP"
                       font.family: Theme.fontFamily; font.pixelSize: 16
                       font.weight: Font.DemiBold; color: Theme.text }
                Rectangle {
                    width: parent.width; height: 8; radius: 4; color: Theme.surfaceHover
                    Rectangle {
                        width: parent.width * Math.min(1, root.d.xp / Math.max(1, root.d.xpNext))
                        height: parent.height; radius: 4; color: Theme.accent
                        Behavior on width { NumberAnimation { duration: Theme.animMs } }
                    }
                }
            }
        }

        Row {
            width: parent.width
            spacing: 12

            Card {
                width: (parent.width - 12) * 0.55
                title: "SCREEN TIME TODAY"
                Text {
                    text: root.d.screenTime.usedMin + " of " + root.d.screenTime.limitMin + " min"
                    font.family: Theme.fontFamily; font.pixelSize: 18
                    font.weight: Font.DemiBold; color: Theme.text
                }
                Rectangle {
                    width: parent.width; height: 8; radius: 4; color: Theme.surfaceHover
                    Rectangle {
                        width: parent.width * Math.min(1,
                            root.d.screenTime.usedMin / Math.max(1, root.d.screenTime.limitMin))
                        height: parent.height; radius: 4
                        color: root.d.screenTime.usedMin > root.d.screenTime.limitMin * 0.85
                               ? Theme.warning : Theme.accent
                    }
                }
                Repeater {
                    model: root.d.screenTime.apps
                    delegate: Row {
                        required property var modelData
                        width: parent.width
                        Text { width: parent.width - 60; text: modelData.name
                               font.family: Theme.fontFamily; font.pixelSize: 13; color: Theme.text }
                        Text { width: 60; horizontalAlignment: Text.AlignRight
                               text: modelData.min + " min"; font.family: Theme.fontFamily
                               font.pixelSize: 13; color: Theme.textSecondary }
                    }
                }
            }

            Card {
                width: (parent.width - 12) * 0.45
                title: "TODAY'S QUESTS"
                Repeater {
                    model: root.d.quests
                    delegate: Row {
                        required property var modelData
                        width: parent.width; spacing: 8
                        Text { text: modelData.done ? "✓" : "○"; font.pixelSize: 14
                               color: modelData.done ? Theme.accent : Theme.textSecondary }
                        Text { width: parent.width - 70; text: modelData.title
                               font.family: Theme.fontFamily; font.pixelSize: 13
                               color: Theme.text; wrapMode: Text.Wrap }
                        Text { width: 44; horizontalAlignment: Text.AlignRight
                               text: "+" + modelData.points; font.family: Theme.fontFamily
                               font.pixelSize: 13; font.weight: Font.DemiBold; color: Theme.gold }
                    }
                }
            }
        }

        Card {
            width: parent.width
            title: "UP NEXT"
            Repeater {
                model: root.d.upNext
                delegate: Rectangle {
                    required property var modelData
                    width: parent.width; height: 46; radius: Theme.radiusSmall
                    color: hover.containsMouse ? Theme.surfaceHover : Theme.surfaceMuted
                    Column {
                        anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                        anchors.leftMargin: 12; spacing: 1
                        Text { text: modelData.title; font.family: Theme.fontFamily
                               font.pixelSize: 14; font.weight: Font.DemiBold; color: Theme.text }
                        Text { text: modelData.detail; font.family: Theme.fontFamily
                               font.pixelSize: 12; color: Theme.textSecondary }
                    }
                    Text { anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                           anchors.rightMargin: 12; text: "›"; font.pixelSize: 20
                           color: Theme.textSecondary }
                    MouseArea {
                        id: hover; anchors.fill: parent; hoverEnabled: true
                        onClicked: State.goWorkspace(modelData.workspace)
                    }
                }
            }
        }
    }
}
