import QtQuick
import Qt5Compat.GraphicalEffects
import Quickshell

import "../../../theme"
import "../../../services"
import "../../../components"

Card {
    id: root

    padding: 0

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
    }

    Item {
        anchors.fill: parent
        visible: AlbumService.hasPhotos
        layer.enabled: true
        layer.effect: OpacityMask {
            maskSource: Rectangle {
                width: root.width
                height: root.height
                radius: root.radius
            }
        }

        Image {
            id: imgA
            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: true
            smooth: true
            sourceSize.width: 640
            sourceSize.height: 640
            scale: root.aOnTop ? 1.07 : 1.0
            opacity: root.aOnTop ? 1.0 : 0.0
            Behavior on opacity { NumberAnimation { duration: 600; easing.type: Easing.InOutQuad } }
            Behavior on scale { NumberAnimation { duration: 6000; easing.type: Easing.InOutSine } }
        }

        Image {
            id: imgB
            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: true
            smooth: true
            sourceSize.width: 640
            sourceSize.height: 640
            scale: root.aOnTop ? 1.0 : 1.07
            opacity: root.aOnTop ? 0.0 : 1.0
            Behavior on opacity { NumberAnimation { duration: 600; easing.type: Easing.InOutQuad } }
            Behavior on scale { NumberAnimation { duration: 6000; easing.type: Easing.InOutSine } }
        }

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 54
            opacity: root.hovered ? 1.0 : 0.0
            Behavior on opacity { NumberAnimation { duration: 200 } }
            gradient: Gradient {
                orientation: Gradient.Vertical
                GradientStop { position: 0.0; color: "transparent" }
                GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.72) }
            }
        }
    }

    Column {
        anchors.centerIn: parent
        width: parent.width - 24
        spacing: 4
        visible: !AlbumService.hasPhotos

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "󰋩"
            font.family: Theme.fontMono
            font.pixelSize: 24
            color: Theme.text
        }

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: "Album vacio"
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSizeSmall
            font.weight: Font.DemiBold
            color: Theme.text
        }

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: "~/Pictures/Album"
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSizeLabel
            color: Theme.textMuted
        }
    }

    MouseArea {
        anchors.fill: parent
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
        Behavior on opacity { NumberAnimation { duration: 200 } }

        Rectangle {
            height: 22
            width: cardCounter.implicitWidth + 12
            radius: 11
            color: Qt.rgba(0, 0, 0, 0.60)
            anchors.verticalCenter: parent.verticalCenter

            Text {
                id: cardCounter
                anchors.centerIn: parent
                text: `${AlbumService.currentIndex + 1} / ${AlbumService.photoCount}`
                font.family: Theme.fontMono
                font.pixelSize: 10
                font.weight: Font.DemiBold
                color: "#ffffff"
            }
        }

        Item {
            width: Math.max(0, parent.width - cardCounter.implicitWidth - 12 - (AlbumService.photoCount > 1 ? 80 : 28))
            height: 1
        }

        Rectangle {
            visible: AlbumService.photoCount > 1
            width: 22
            height: 22
            radius: 11
            color: Qt.rgba(0, 0, 0, 0.60)
            Text { anchors.centerIn: parent; text: "󰅁"; font.family: Theme.fontMono; font.pixelSize: 13; color: "#ffffff" }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: AlbumService.prev() }
        }

        Rectangle {
            visible: AlbumService.photoCount > 1
            width: 22
            height: 22
            radius: 11
            color: Qt.rgba(0, 0, 0, 0.60)
            Text { anchors.centerIn: parent; text: "󰅂"; font.family: Theme.fontMono; font.pixelSize: 13; color: "#ffffff" }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: AlbumService.next() }
        }

        Rectangle {
            width: 22
            height: 22
            radius: 11
            color: Qt.rgba(0, 0, 0, 0.60)
            Text { anchors.centerIn: parent; text: "󰉋"; font.family: Theme.fontMono; font.pixelSize: 12; color: "#ffffff" }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: AlbumService.openFolder() }
        }
    }
}
