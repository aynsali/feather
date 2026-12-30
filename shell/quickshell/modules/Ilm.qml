import QtQuick

// Ilm / Learn: subject + chapter path, from state.json subjects[].
// Tapping the current chapter opens Learn (parent-sent lessons live there).
Item {
    id: root
    implicitHeight: col.implicitHeight
    Column {
        id: col
        width: parent.width
        spacing: 14

        Text { text: "Ilm"; font.family: Theme.fontFamily; font.pixelSize: 26
               font.weight: Font.Bold; color: Theme.text }
        Text { text: "Pick up where you left off. New lessons arrive from your parent."
               font.family: Theme.fontFamily; font.pixelSize: 13; color: Theme.textSecondary }

        Repeater {
            model: State.data.subjects
            delegate: Card {
                required property var modelData
                width: parent.width
                title: modelData.name.toUpperCase()

                Repeater {
                    model: modelData.chapters
                    delegate: Row {
                        required property var modelData
                        required property int index
                        width: parent.width; spacing: 10

                        // Path node: done = filled check, current = ring, next = hollow
                        Rectangle {
                            width: 26; height: 26; radius: 13
                            color: modelData.done ? Theme.accent
                                 : modelData.current ? Theme.accentSoft : Theme.surfaceMuted
                            border.width: modelData.current ? 2 : 1
                            border.color: modelData.current || modelData.done
                                          ? Theme.accent : Theme.separator
                            Text {
                                anchors.centerIn: parent
                                text: modelData.done ? "✓" : (index + 1)
                                font.family: Theme.fontFamily; font.pixelSize: 12
                                font.weight: Font.DemiBold
                                color: modelData.done ? Theme.onAccent : Theme.text
                            }
                        }
                        Text {
                            width: parent.width - 150
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.title
                            font.family: Theme.fontFamily; font.pixelSize: 14
                            font.weight: modelData.current ? Font.DemiBold : Font.Normal
                            color: modelData.done ? Theme.textSecondary : Theme.text
                        }
                        Rectangle {
                            visible: modelData.current
                            width: 104; height: 28; radius: 14; color: Theme.accent
                            anchors.verticalCenter: parent.verticalCenter
                            Text { anchors.centerIn: parent; text: "Continue"
                                   font.family: Theme.fontFamily; font.pixelSize: 12
                                   font.weight: Font.DemiBold; color: Theme.onAccent }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: State.launch("feather-learn", "ilm",
                                                        ["swaymsg", "exec", "feather-learn"])
                            }
                        }
                    }
                }
            }
        }
    }
}
