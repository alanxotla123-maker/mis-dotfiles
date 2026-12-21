import QtQuick
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Widgets

import "../../theme"
import "../../services"

Item {
    id: root

    property bool active: true
    property bool expanded: false
    property bool aOnTop: true

    readonly property int pillWidth: Theme.capsuleHeight + (AlbumService.hasPhotos ? 34 : 0)
    readonly property int cardWidth: 320
    readonly property int cardHeight: 320
    readonly property int dropGap: 8

    readonly property bool pointerInside: pillHover.hovered || cardHover.hovered

    // Bounds reported to Bar.qml input mask while expanded.
    readonly property real maskWidth: root.expanded ? root.cardWidth : root.pillWidth
    readonly property real maskHeight: root.expanded
        ? (Theme.capsuleHeight + root.dropGap + root.cardHeight + 6)
        : Theme.capsuleHeight

    width: root.pillWidth
    height: Theme.capsuleHeight

    onPointerInsideChanged: {
        if (root.pointerInside && root.active) {
            closeTimer.stop()
            if (!root.expanded)
                openTimer.restart()
        } else {
            openTimer.stop()
            if (root.expanded)
                closeTimer.restart()
        }
    }

    onExpandedChanged: {
        if (root.expanded)
            AlbumService.hold()
        else
            AlbumService.release()
    }

    Component.onDestruction: {
        if (root.expanded)
            AlbumService.release()
    }

    function syncImage(): void {
        const src = AlbumService.currentUrl
        if (src === "") {
            bigA.source = ""
            bigB.source = ""
            return
        }
        const cur = root.aOnTop ? bigA : bigB
        if (cur.source.toString() === src)
            return
        const nxt = root.aOnTop ? bigB : bigA
        nxt.source = src
        root.aOnTop = !root.aOnTop
    }

    Connections {
        target: AlbumService
        function onCurrentUrlChanged(): void { root.syncImage() }
    }

    Component.onCompleted: root.syncImage()

    Timer {
        id: openTimer
        interval: 90
        repeat: false
        onTriggered: if (root.pointerInside && root.active) root.expanded = true
    }

    Timer {
        id: closeTimer
        interval: 260
        repeat: false
        onTriggered: if (!root.pointerInside) root.expanded = false
    }

    // Compact pill on the top bar
    Rectangle {
        id: pill
        width: root.pillWidth
        height: Theme.capsuleHeight
        radius: height / 2
        color: pillHover.hovered ? Theme.islandSurfaceHover : Theme.islandGround
        border.color: Theme.islandRim
        border.width: 1

        Behavior on color { ColorAnimation { duration: Theme.durationFast } }

        HoverHandler {
            id: pillHover
            enabled: root.active
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.active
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
            anchors.centerIn: parent
            spacing: 6

            ClippingRectangle {
                width: Math.round(Theme.capsuleHeight * 0.68)
                height: width
                radius: width / 2
                anchors.verticalCenter: parent.verticalCenter
                color: miniArt.visible ? "transparent" : Theme.surfaceHoverIn(QsWindow.window)

                Image {
                    id: miniArt
                    anchors.fill: parent
                    source: AlbumService.currentUrl
                    visible: source != "" && status === Image.Ready
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    sourceSize.width: 64
                    sourceSize.height: 64
                }

                Text {
                    anchors.centerIn: parent
                    visible: !miniArt.visible
                    text: "󰋩"
                    font.family: Theme.fontMono
                    font.pixelSize: 13
                    color: Theme.textMuted
                }
            }

            Text {
                visible: AlbumService.hasPhotos
                anchors.verticalCenter: parent.verticalCenter
                text: `${AlbumService.currentIndex + 1}`
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeLabel
                font.weight: Font.DemiBold
                color: Theme.textMuted
            }
        }
    }

    // Expanded hover preview card right below the bar pill
    Rectangle {
        id: previewCard
        x: 0
        y: Theme.capsuleHeight + root.dropGap
        width: root.cardWidth
        height: root.cardHeight
        radius: Theme.radiusLarge
        color: Theme.islandGround
        border.color: Theme.islandRim
        border.width: 1
        clip: true

        opacity: root.expanded ? 1.0 : 0.0
        scale: root.expanded ? 1.0 : 0.92
        transformOrigin: Item.TopLeft
        visible: opacity > 0.01

        Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

        HoverHandler {
            id: cardHover
            enabled: root.expanded
        }

        Item {
            anchors.fill: parent
            visible: AlbumService.hasPhotos
            layer.enabled: true
            layer.effect: OpacityMask {
                maskSource: Rectangle {
                    width: previewCard.width
                    height: previewCard.height
                    radius: previewCard.radius
                }
            }

            Image {
                id: bigA
                anchors.fill: parent
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: true
                smooth: true
                sourceSize.width: 720
                sourceSize.height: 720
                scale: root.aOnTop ? 1.07 : 1.0
                opacity: root.aOnTop ? 1.0 : 0.0
                Behavior on opacity { NumberAnimation { duration: 600; easing.type: Easing.InOutQuad } }
                Behavior on scale { NumberAnimation { duration: 6000; easing.type: Easing.InOutSine } }
            }

            Image {
                id: bigB
                anchors.fill: parent
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: true
                smooth: true
                sourceSize.width: 720
                sourceSize.height: 720
                scale: root.aOnTop ? 1.0 : 1.07
                opacity: root.aOnTop ? 0.0 : 1.0
                Behavior on opacity { NumberAnimation { duration: 600; easing.type: Easing.InOutQuad } }
                Behavior on scale { NumberAnimation { duration: 6000; easing.type: Easing.InOutSine } }
            }

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 60
                gradient: Gradient {
                    orientation: Gradient.Vertical
                    GradientStop { position: 0.0; color: "transparent" }
                    GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.72) }
                }
            }
        }

        Column {
            anchors.centerIn: parent
            spacing: 6
            visible: !AlbumService.hasPhotos

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "󰋩"
                font.family: Theme.fontMono
                font.pixelSize: 30
                color: Theme.text
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Copia fotos en ~/Pictures/Album"
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.textMuted
            }
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.expanded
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
            anchors.margins: 12
            spacing: 6
            visible: AlbumService.hasPhotos

            Rectangle {
                height: 24
                width: counterLbl.implicitWidth + 14
                radius: 12
                color: Qt.rgba(0, 0, 0, 0.62)
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    id: counterLbl
                    anchors.centerIn: parent
                    text: `${AlbumService.currentIndex + 1} / ${AlbumService.photoCount}`
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                    font.weight: Font.DemiBold
                    color: "#ffffff"
                }
            }

            Item {
                width: Math.max(0, parent.width - counterLbl.implicitWidth - 14 - (AlbumService.photoCount > 1 ? 86 : 32))
                height: 1
            }

            Rectangle {
                visible: AlbumService.photoCount > 1
                width: 24
                height: 24
                radius: 12
                color: Qt.rgba(0, 0, 0, 0.62)
                Text { anchors.centerIn: parent; text: "󰅁"; font.family: Theme.fontMono; font.pixelSize: 14; color: "#ffffff" }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: AlbumService.prev() }
            }

            Rectangle {
                visible: AlbumService.photoCount > 1
                width: 24
                height: 24
                radius: 12
                color: Qt.rgba(0, 0, 0, 0.62)
                Text { anchors.centerIn: parent; text: "󰅂"; font.family: Theme.fontMono; font.pixelSize: 14; color: "#ffffff" }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: AlbumService.next() }
            }

            Rectangle {
                width: 24
                height: 24
                radius: 12
                color: Qt.rgba(0, 0, 0, 0.62)
                Text { anchors.centerIn: parent; text: "󰉋"; font.family: Theme.fontMono; font.pixelSize: 12; color: "#ffffff" }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: AlbumService.openFolder() }
            }
        }
    }
}
