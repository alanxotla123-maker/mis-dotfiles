pragma ComponentBehavior: Bound

import QtQuick
import Qt.labs.folderlistmodel
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Io

import "../../theme"
import "../../services"

Item {
    id: root

    property string family: "4x2"
    property var ink: DesktopService.inkFor(null)
    property string folderPath: Quickshell.env("HOME") + "/Pictures/Album"
    property int intervalMs: 15000

    property int currentIndex: 0
    property var order: []
    property bool aOnTop: true
    property bool hovered: hoverArea.hovered

    readonly property int photoCount: folderModel.count
    readonly property bool hasPhotos: root.photoCount > 0

    function rebuildOrder(keepCurrentIdx: int): void {
        const n = root.photoCount
        if (n <= 0) {
            root.order = []
            return
        }
        const arr = []
        for (let i = 0; i < n; i++)
            arr.push(i)
        for (let i = n - 1; i > 0; i--) {
            const j = Math.floor(Math.random() * (i + 1))
            const tmp = arr[i]
            arr[i] = arr[j]
            arr[j] = tmp
        }
        if (keepCurrentIdx >= 0 && n > 1 && arr[0] === keepCurrentIdx) {
            const swap = arr[0]
            arr[0] = arr[n - 1]
            arr[n - 1] = swap
        }
        root.order = arr
    }

    function fileAt(pos: int): string {
        if (root.photoCount <= 0)
            return ""
        if (root.order.length !== root.photoCount)
            root.rebuildOrder(-1)
        const safe = ((pos % root.photoCount) + root.photoCount) % root.photoCount
        const modelIdx = root.order[safe]
        const url = folderModel.get(modelIdx, "fileUrl")
        return url ? String(url) : ""
    }

    function showIndex(pos: int): void {
        if (!root.hasPhotos) {
            imgA.source = ""
            imgB.source = ""
            return
        }
        if (root.order.length !== root.photoCount)
            root.rebuildOrder(-1)
        const safe = ((pos % root.photoCount) + root.photoCount) % root.photoCount
        root.currentIndex = safe
        const src = root.fileAt(safe)
        if (src === "")
            return
        const nextImg = root.aOnTop ? imgB : imgA
        const curImg = root.aOnTop ? imgA : imgB
        if (curImg.source.toString() === src)
            return
        nextImg.source = src
        root.aOnTop = !root.aOnTop
    }

    function nextPhoto(): void {
        if (root.photoCount <= 1)
            return
        if (root.currentIndex + 1 >= root.photoCount) {
            const lastShown = root.order[root.currentIndex] ?? -1
            root.rebuildOrder(lastShown)
            root.showIndex(0)
        } else {
            root.showIndex(root.currentIndex + 1)
        }
        rotateTimer.restart()
    }

    function prevPhoto(): void {
        if (root.photoCount <= 1)
            return
        root.showIndex(root.currentIndex - 1)
        rotateTimer.restart()
    }

    function openFolder(): void {
        openProc.running = false
        openProc.command = ["xdg-open", root.folderPath]
        openProc.running = true
    }

    Process {
        id: openProc
    }

    FolderListModel {
        id: folderModel
        folder: "file://" + root.folderPath
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp", "*.avif", "*.bmp", "*.JPG", "*.JPEG", "*.PNG", "*.WEBP"]
        showDirs: false
        showFiles: true
        sortField: FolderListModel.Time
        sortReversed: true

        onCountChanged: {
            if (count <= 0) {
                root.currentIndex = 0
                root.order = []
                imgA.source = ""
                imgB.source = ""
            } else {
                root.rebuildOrder(-1)
                root.showIndex(0)
            }
        }
    }

    Timer {
        id: rotateTimer
        interval: root.intervalMs
        running: root.visible && root.photoCount > 1 && !root.hovered && !DesktopService.editing
        repeat: true
        onTriggered: root.nextPhoto()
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
                       root.hasPhotos ? 0.92 : (DesktopService.opacityOf(null) / 100))
        border.color: root.ink.border
        border.width: 1
        clip: true

        Item {
            anchors.fill: parent
            visible: root.hasPhotos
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
                opacity: root.aOnTop ? 1.0 : 0.0
                Behavior on opacity { NumberAnimation { duration: 700; easing.type: Easing.InOutQuad } }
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
                opacity: root.aOnTop ? 0.0 : 1.0
                Behavior on opacity { NumberAnimation { duration: 700; easing.type: Easing.InOutQuad } }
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

        // Empty state placeholder prompting user to drop photos in ~/Pictures/Album
        Column {
            anchors.centerIn: parent
            width: parent.width - 28
            spacing: 5
            visible: !root.hasPhotos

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

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                text: "(Clic para abrir la carpeta)"
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeLabel
                color: root.ink.accent
            }
        }

        // Click anywhere on photo to advance (or open folder when empty)
        MouseArea {
            anchors.fill: parent
            enabled: !DesktopService.editing
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (!root.hasPhotos)
                    root.openFolder()
                else
                    root.nextPhoto()
            }
            onWheel: wheel => {
                if (!root.hasPhotos)
                    return
                if (wheel.angleDelta.y > 0)
                    root.prevPhoto()
                else if (wheel.angleDelta.y < 0)
                    root.nextPhoto()
            }
        }

        // Subtle hover overlay bar: photo index + prev/next + open folder button
        Row {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 10
            spacing: 6
            visible: root.hasPhotos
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
                    text: `${root.currentIndex + 1} / ${root.photoCount}`
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                    font.weight: Font.DemiBold
                    color: "#ffffff"
                }
            }

            Item {
                width: Math.max(0, parent.width - counterText.implicitWidth - 14 - (root.photoCount > 1 ? 82 : 30))
                height: 1
            }

            Rectangle {
                visible: root.photoCount > 1
                width: 22
                height: 22
                radius: 11
                color: Qt.rgba(0, 0, 0, 0.58)
                Text {
                    anchors.centerIn: parent
                    text: "󰅁"
                    font.family: Theme.fontMono
                    font.pixelSize: 13
                    color: "#ffffff"
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.prevPhoto()
                }
            }

            Rectangle {
                visible: root.photoCount > 1
                width: 22
                height: 22
                radius: 11
                color: Qt.rgba(0, 0, 0, 0.58)
                Text {
                    anchors.centerIn: parent
                    text: "󰅂"
                    font.family: Theme.fontMono
                    font.pixelSize: 13
                    color: "#ffffff"
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.nextPhoto()
                }
            }

            Rectangle {
                width: 22
                height: 22
                radius: 11
                color: Qt.rgba(0, 0, 0, 0.58)
                Text {
                    anchors.centerIn: parent
                    text: "󰉋"
                    font.family: Theme.fontMono
                    font.pixelSize: 12
                    color: "#ffffff"
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.openFolder()
                }
            }
        }
    }
}
