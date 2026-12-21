pragma Singleton

import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property string folderPath: Quickshell.env("HOME") + "/Pictures/Album"
    property int intervalMs: 6000
    property int holdCount: 0

    property int currentIndex: 0
    property var order: []
    property string currentUrl: ""

    readonly property int photoCount: folderModel.count
    readonly property bool hasPhotos: root.photoCount > 0

    function rebuildOrder(avoidModelIdx: int): void {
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
        if (avoidModelIdx >= 0 && n > 1 && arr[0] === avoidModelIdx) {
            const swap = arr[0]
            arr[0] = arr[n - 1]
            arr[n - 1] = swap
        }
        root.order = arr
    }

    function resolveUrl(pos: int): string {
        if (root.photoCount <= 0)
            return ""
        if (root.order.length !== root.photoCount)
            root.rebuildOrder(-1)
        const safe = ((pos % root.photoCount) + root.photoCount) % root.photoCount
        const modelIdx = root.order[safe]
        const url = folderModel.get(modelIdx, "fileUrl")
        return url ? String(url) : ""
    }

    function show(pos: int): void {
        if (!root.hasPhotos) {
            root.currentIndex = 0
            root.currentUrl = ""
            return
        }
        if (root.order.length !== root.photoCount)
            root.rebuildOrder(-1)
        const safe = ((pos % root.photoCount) + root.photoCount) % root.photoCount
        root.currentIndex = safe
        root.currentUrl = root.resolveUrl(safe)
    }

    function next(): void {
        if (root.photoCount <= 1)
            return
        if (root.currentIndex + 1 >= root.photoCount) {
            const lastModelIdx = root.order[root.currentIndex] ?? -1
            root.rebuildOrder(lastModelIdx)
            root.show(0)
        } else {
            root.show(root.currentIndex + 1)
        }
        rotateTimer.restart()
    }

    function prev(): void {
        if (root.photoCount <= 1)
            return
        root.show(root.currentIndex - 1)
        rotateTimer.restart()
    }

    function hold(): void {
        root.holdCount += 1
    }

    function release(): void {
        root.holdCount = Math.max(0, root.holdCount - 1)
    }

    function openFolder(): void {
        openProc.running = false
        openProc.command = ["xdg-open", root.folderPath]
        openProc.running = true
    }

    readonly property Process openProc: Process {}

    readonly property FolderListModel folderModel: FolderListModel {
        folder: "file://" + root.folderPath
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp", "*.avif", "*.bmp", "*.JPG", "*.JPEG", "*.PNG", "*.WEBP"]
        showDirs: false
        showFiles: true
        sortField: FolderListModel.Time
        sortReversed: true

        onCountChanged: {
            if (count <= 0) {
                root.order = []
                root.currentIndex = 0
                root.currentUrl = ""
            } else {
                root.rebuildOrder(-1)
                root.show(0)
            }
        }
        onStatusChanged: {
            if (status === FolderListModel.Ready && count > 0 && root.currentUrl === "") {
                root.rebuildOrder(-1)
                root.show(0)
            }
        }
    }

    readonly property Timer rotateTimer: Timer {
        interval: root.intervalMs
        running: root.photoCount > 1
        repeat: true
        onTriggered: root.next()
    }
}
