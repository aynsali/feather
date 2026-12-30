import QtQuick

// Build: Python -> Linux -> Arduino stages, parent-unlocked (state.json).
Item {
    id: root
    implicitHeight: col.implicitHeight
    Column {
        id: col
        width: parent.width
        spacing: 14

        Text { text: "Build"; font.family: Theme.fontFamily; font.pixelSize: 26
               font.weight: Font.Bold; color: Theme.text }
        Text { text: "Python first, then Linux, then real Arduino projects."
               font.family: Theme.fontFamily; font.pixelSize: 13; color: Theme.textSecondary }

        Repeater {
            model: State.data.buildStages
            delegate: Card {
                required property var modelData
                width: parent.width
                opacity: modelData.status === "locked" ? 0.55 : 1.0

                Row {
                    width: parent.width; spacing: 10
                    Text { width: parent.width - 130; text: modelData.name
                           font.family: Theme.fontFamily; font.pixelSize: 18
                           font.weight: Font.Bold; color: Theme.text }
                    Text {
                        width: 120; horizontalAlignment: Text.AlignRight
                        text: modelData.status === "locked" ? "Locked"
                            : modelData.status === "done" ? "Done ✓" : "In progress"
                        font.family: Theme.fontFamily; font.pixelSize: 12
                        font.weight: Font.DemiBold
                        color: modelData.status === "locked" ? Theme.textSecondary : Theme.accent
                    }
                }
                Rectangle {
                    width: parent.width; height: 8; radius: 4; color: Theme.surfaceHover
                    Rectangle {
                        width: parent.width * Math.max(0, Math.min(1, modelData.progress))
                        height: parent.height; radius: 4; color: Theme.accent
                    }
                }
                Repeater {
                    model: modelData.missions
                    delegate: Text {
                        required property var modelData
                        text: "·  " + modelData
                        font.family: Theme.fontFamily; font.pixelSize: 13; color: Theme.text
                    }
                }
                Rectangle {
                    visible: modelData.status === "current"
                    width: 150; height: 32; radius: 16; color: Theme.accent
                    Text { anchors.centerIn: parent; text: "Open Code"
                           font.family: Theme.fontFamily; font.pixelSize: 13
                           font.weight: Font.DemiBold; color: Theme.onAccent }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: State.launch("feather-code", "build",
                                                ["swaymsg", "exec", "feather-code"])
                    }
                }
            }
        }
    }
}
