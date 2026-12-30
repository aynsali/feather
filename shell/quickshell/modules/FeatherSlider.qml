import QtQuick

// Small macOS-style slider (horizontal or vertical), no QtQuick.Controls
// dependency so styling stays exactly on-token.
Item {
    id: slider
    property real value: 0.5            // 0..1
    property bool vertical: false
    signal moved(real value)

    implicitWidth: vertical ? 28 : 160
    implicitHeight: vertical ? 130 : 28

    Rectangle {
        anchors.centerIn: parent
        width: slider.vertical ? 5 : parent.width
        height: slider.vertical ? parent.height : 5
        radius: 3
        color: Theme.surfaceHover

        Rectangle {
            anchors.left: slider.vertical ? undefined : parent.left
            anchors.bottom: slider.vertical ? parent.bottom : undefined
            width: slider.vertical ? parent.width : parent.width * slider.value
            height: slider.vertical ? parent.height * slider.value : parent.height
            radius: 3
            color: Theme.accent
        }
    }

    Rectangle {
        width: 18; height: 18; radius: 9
        color: Theme.surface
        border.width: 1
        border.color: Theme.separator
        x: slider.vertical ? (parent.width - width) / 2
                           : slider.value * (parent.width - width)
        y: slider.vertical ? (1 - slider.value) * (parent.height - height)
                           : (parent.height - height) / 2
    }

    MouseArea {
        anchors.fill: parent
        function update(mx, my) {
            var v = slider.vertical ? 1 - my / height : mx / width;
            slider.value = Math.max(0, Math.min(1, v));
            slider.moved(slider.value);
        }
        onPressed: function(mouse) { update(mouse.x, mouse.y); }
        onPositionChanged: function(mouse) { if (pressed) update(mouse.x, mouse.y); }
    }
}
