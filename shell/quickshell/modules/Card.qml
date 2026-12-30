import QtQuick

// One soft filled card. Title optional; children go in the column.
Rectangle {
    id: card
    property string title: ""
    default property alias content: column.data
    radius: Theme.radius
    color: Theme.surface
    border.width: 1
    border.color: Theme.separator
    implicitHeight: column.implicitHeight + 28

    Column {
        id: column
        anchors { left: parent.left; right: parent.right; top: parent.top }
        anchors.margins: 14
        spacing: 8

        Text {
            visible: card.title !== ""
            text: card.title
            font.family: Theme.fontFamily
            font.pixelSize: 13
            font.weight: Font.DemiBold
            color: Theme.textSecondary
        }
    }
}
