pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Item {
    id: root

    property string username: ""
    property int currentYear: new Date().getFullYear()
    property int totalContributions: 0
    property int currentMonthCount: 0
    property string currentMonthName: Qt.formatDate(new Date(), "MMM").toUpperCase()
    property bool isLoading: false
    property bool loaded: false
    property bool compact: false
    property color accentColor: "#30d158"

    signal refreshRequested()

    implicitHeight: root.compact ? 32 : 40

    Row {
        anchors.left: parent.left
        anchors.right: monthPill.visible ? monthPill.left : parent.right
        anchors.rightMargin: monthPill.visible ? 8 : 0
        anchors.verticalCenter: parent.verticalCenter
        spacing: root.compact ? 7 : 9

        Rectangle {
            width: root.compact ? 28 : 36
            height: width
            radius: root.compact ? 8 : 10
            anchors.verticalCenter: parent.verticalCenter
            color: Qt.rgba(1, 1, 1, 0.08)
            border.color: Qt.rgba(1, 1, 1, 0.16)
            border.width: 1

            Image {
                anchors.centerIn: parent
                width: root.compact ? 16 : 20
                height: width
                source: "file://" + Quickshell.shellPath("assets/github/github.svg")
                fillMode: Image.PreserveAspectFit
                smooth: true
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (root.username !== "")
                        Quickshell.execDetached(["xdg-open", "https://github.com/" + root.username])
                }
            }
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1

            Row {
                spacing: 5

                Text {
                    text: root.username !== "" ? "@" + root.username : "github"
                    color: "#ffffff"
                    font.family: "sans-serif"
                    font.pixelSize: root.compact ? 11 : 13
                    font.bold: true
                    elide: Text.ElideRight
                    width: Math.min(implicitWidth, root.compact ? 96 : 165)
                }

                Rectangle {
                    visible: !root.compact
                    height: 15
                    width: yearText.implicitWidth + 9
                    radius: 4
                    anchors.verticalCenter: parent.verticalCenter
                    color: Qt.rgba(1, 1, 1, 0.12)

                    Text {
                        id: yearText
                        anchors.centerIn: parent
                        text: String(root.currentYear)
                        color: "#ffffff"
                        font.family: "sans-serif"
                        font.pixelSize: 9
                        font.bold: true
                    }
                }

                Rectangle {
                    visible: root.isLoading
                    width: 6
                    height: 6
                    radius: 3
                    anchors.verticalCenter: parent.verticalCenter
                    color: root.accentColor

                    SequentialAnimation on opacity {
                        running: root.isLoading && root.visible
                        loops: Animation.Infinite
                        NumberAnimation { from: 0.25; to: 1.0; duration: 400 }
                        NumberAnimation { from: 1.0; to: 0.25; duration: 400 }
                    }
                }
            }

            Text {
                opacity: root.loaded ? 1 : 0.45
                Behavior on opacity { NumberAnimation { duration: 180 } }
                text: root.loaded
                    ? root.totalContributions.toLocaleString() + (root.compact ? " commits" : " contributions")
                    : "loading..."
                color: Qt.rgba(1, 1, 1, 0.88)
                font.family: "sans-serif"
                font.pixelSize: root.compact ? 10 : 11
                font.bold: true
            }
        }
    }

    Rectangle {
        id: monthPill
        visible: !root.compact
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: 62
        height: 36
        radius: 9
        opacity: root.loaded ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 180 } }
        color: Qt.rgba(1, 1, 1, 0.06)
        border.color: Qt.rgba(1, 1, 1, 0.16)
        border.width: 1

        Column {
            anchors.centerIn: parent
            spacing: 0

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: String(root.currentMonthCount)
                color: "#ffffff"
                font.family: "sans-serif"
                font.pixelSize: 14
                font.bold: true
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.currentMonthName
                color: Qt.rgba(1, 1, 1, 0.65)
                font.family: "sans-serif"
                font.pixelSize: 8
                font.bold: true
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.refreshRequested()
        }
    }
}
