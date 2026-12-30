pragma ComponentBehavior: Bound

import QtQuick

Item {
    id: root

    property var hoveredDay: null
    property int currentStreak: 0
    property int longestStreak: 0
    property bool loaded: false
    property bool showStreaks: false

    implicitHeight: 15

    Row {
        anchors.left: parent.left
        anchors.right: legend.left
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        spacing: 5
        visible: !!root.hoveredDay

        Rectangle {
            width: 4
            height: 4
            radius: 2
            anchors.verticalCenter: parent.verticalCenter
            color: (root.hoveredDay && root.hoveredDay.count === 0)
                ? Qt.rgba(1, 1, 1, 0.45)
                : "#39d353"
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 10
            elide: Text.ElideRight
            text: {
                if (!root.hoveredDay)
                    return ""
                if (root.hoveredDay.isFuture)
                    return root.hoveredDay.label + " - Upcoming"
                const c = root.hoveredDay.count
                const label = c === 0 ? "No contributions" : (c + (c === 1 ? " contribution" : " contributions"))
                return root.hoveredDay.label + " - " + label
            }
            color: "#ffffff"
            font.family: "sans-serif"
            font.pixelSize: 9
            font.bold: true
        }
    }

    Text {
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        visible: !root.hoveredDay && root.loaded && root.showStreaks
        text: "Streak: " + root.currentStreak + "d   Best: " + root.longestStreak + "d"
        color: Qt.rgba(1, 1, 1, 0.62)
        font.family: "sans-serif"
        font.pixelSize: 9
        font.bold: true
    }

    Row {
        id: legend
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: 3

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "Less"
            color: Qt.rgba(1, 1, 1, 0.56)
            font.family: "sans-serif"
            font.pixelSize: 8
        }

        Repeater {
            model: [
                Qt.rgba(1, 1, 1, 0.06),
                "#0e4429",
                "#006d32",
                "#26a641",
                "#39d353"
            ]
            delegate: Rectangle {
                required property color modelData
                required property int index
                width: 7
                height: 7
                radius: 1.5
                anchors.verticalCenter: parent.verticalCenter
                color: modelData
                border.width: index === 0 ? 0.6 : 0
                border.color: Qt.rgba(1, 1, 1, 0.08)
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "More"
            color: Qt.rgba(1, 1, 1, 0.56)
            font.family: "sans-serif"
            font.pixelSize: 8
        }
    }
}
