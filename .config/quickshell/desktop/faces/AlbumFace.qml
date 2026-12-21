pragma ComponentBehavior: Bound

import QtQuick
import Qt5Compat.GraphicalEffects
import Quickshell

import "../../theme"
import "../../services"

Item {
    id: root

    property string family: "4x2"
    property var ink: DesktopService.inkFor(null)

    property bool aOnTop: true
    property bool hovered: hoverArea.hovered

    function syncImage(): void {
        const src = AlbumService.currentUrl
        if (src === "") {
            imgA.source = ""
            imgB.source = ""
            return
        }
        const cur = root.aOnTop ? imgA : imgB
        if (cur.source.toString() === src)
            return
        const nxt = root.aOnTop ? imgB : imgA
        nxt.source = src
        root.aOnTop = !root.aOnTop
    }

    Connections {
        target: AlbumService
        function onCurrentUrlChanged(): void { root.syncImage() }
    }

    Component.onCompleted: root.syncImage()

    onHoveredChanged: {
        if (root.hovered)
            AlbumService.hold()
        else
            AlbumService.release()
    }

    Component.onDestruction: {
        if (root.hovered)
            AlbumService.release()
    }

    HoverHandler {
        id: hoverArea
        enabled: !DesktopService.editing
    }

    Rectangle {
        id: frame
        anchors.fill: parent
        radius: Theme.desktopRadius
        color: Qt.rgba(root.ink.ground.r, root.ink.ground.g, root.ink.ground.b,
                       AlbumService.hasPhotos ? 0.92 : (DesktopService.opacityOf(null) / 100))
        border.color: root.ink.border
        border.width: 1
        clip: true

        Item {
            anchors.fill: parent
            visible: AlbumService.hasPhotos
            layer.enabled: true
            layer.effect: OpacityMask {
                maskSource: Rectangle {
                    width: frame.width
                    height: frame.height
                    radius: frame.radius
                }
            }

            Image {
                id: imgA
                anchors.fill: parent
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: true
                smooth: true
                sourceSize.width: 960
                sourceSize.height: 960
                scale: root.aOnTop ? 1.07 : 1.0
                opacity: root.aOnTop ? 1.0 : 0.0
                Behavior on opacity { NumberAnimation { duration: 700; easing.type: Easing.InOutQuad } }
                Behavior on scale { NumberAnimation { duration: 6000; easing.type: Easing.InOutSine } }
            }

            Image {
                id: imgB
                anchors.fill: parent
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: true
                smooth: true
                sourceSize.width: 960
                sourceSize.height: 960
                scale: root.aOnTop ? 1.0 : 1.07
                opacity: root.aOnTop ? 0.0 : 1.0
                Behavior on opacity { NumberAnimation { duration: 700; easing.type: Easing.InOutQuad } }
                Behavior on scale { NumberAnimation { duration: 6000; easing.type: Easing.InOutSine } }
            }

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 56
                opacity: root.hovered ? 1.0 : 0.0
                Behavior on opacity { NumberAnimation { duration: 220 } }
                gradient: Gradient {
                    orientation: Gradient.Vertical
                    GradientStop { position: 0.0; color: "transparent" }
                    GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.72) }
                }
            }
        }

        Column {
            anchors.centerIn: parent
            width: parent.width - 28
            spacing: 5
            visible: !AlbumService.hasPhotos

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "󰋩"
                font.family: Theme.fontMono
                font.pixelSize: root.family === "4x4" ? 34 : 24
                color: root.ink.text
            }

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                text: "Album vacio"
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall
                font.weight: Font.DemiBold
                color: root.ink.text
            }

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                text: "Copia fotos en ~/Pictures/Album"
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeLabel
                color: root.ink.muted
            }
        }

        MouseArea {
            anchors.fill: parent
            enabled: !DesktopService.editing
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (!AlbumService.hasPhotos)
                    AlbumService.openFolder()
                else
                    AlbumService.next()
            }
            onWheel: wheel => {
                if (!AlbumService.hasPhotos)
                    return
                if (wheel.angleDelta.y > 0)
                    AlbumService.prev()
                else if (wheel.angleDelta.y < 0)
                    AlbumService.next()
            }
        }

        Row {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 10
            spacing: 6
            visible: AlbumService.hasPhotos
            opacity: root.hovered ? 1.0 : 0.0
            Behavior on opacity { NumberAnimation { duration: 220 } }

            Rectangle {
                height: 22
                width: counterText.implicitWidth + 14
                radius: 11
                color: Qt.rgba(0, 0, 0, 0.58)
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    id: counterText
                    anchors.centerIn: parent
                    text: `${AlbumService.currentIndex + 1} / ${AlbumService.photoCount}`
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                    font.weight: Font.DemiBold
                    color: "#ffffff"
                }
            }

            Item {
                width: Math.max(0, parent.width - counterText.implicitWidth - 14 - (AlbumService.photoCount > 1 ? 82 : 30))
                height: 1
            }

            Rectangle {
                visible: AlbumService.photoCount > 1
                width: 22
                height: 22
                radius: 11
                color: Qt.rgba(0, 0, 0, 0.58)
                Text { anchors.centerIn: parent; text: "󰅁"; font.family: Theme.fontMono; font.pixelSize: 13; color: "#ffffff" }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: AlbumService.prev() }
            }

            Rectangle {
                visible: AlbumService.photoCount > 1
                width: 22
                height: 22
                radius: 11
                color: Qt.rgba(0, 0, 0, 0.58)
                Text { anchors.centerIn: parent; text: "󰅂"; font.family: Theme.fontMono; font.pixelSize: 13; color: "#ffffff" }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: AlbumService.next() }
            }

            Rectangle {
                width: 22
                height: 22
                radius: 11
                color: Qt.rgba(0, 0, 0, 0.58)
                Text { anchors.centerIn: parent; text: "󰉋"; font.family: Theme.fontMono; font.pixelSize: 12; color: "#ffffff" }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: AlbumService.openFolder() }
            }
        }
    }
}
