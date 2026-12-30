pragma ComponentBehavior: Bound

import QtQuick

Item {
    id: root

    property var daysData: []
    property var monthsData: []
    property int totalCols: 53
    property real animPhase: 56.0
    property bool loaded: false
    property bool showDayLabels: true
    property bool showMonthLabels: true
    property int maxVisibleCols: 53
    property var hoveredDay: null

    signal dayClicked()

    readonly property color colLevel0: Qt.rgba(1, 1, 1, 0.06)
    readonly property color colLevel1: "#0e4429"
    readonly property color colLevel2: "#006d32"
    readonly property color colLevel3: "#26a641"
    readonly property color colLevel4: "#39d353"
    readonly property color colFuture: Qt.rgba(1, 1, 1, 0.025)
    readonly property color accentToday: "#30d158"

    function colorForLevel(level, isFuture) {
        if (isFuture)
            return root.colFuture
        switch (level) {
        case 1: return root.colLevel1
        case 2: return root.colLevel2
        case 3: return root.colLevel3
        case 4: return root.colLevel4
        default: return root.colLevel0
        }
    }

    readonly property int numCols: Math.min(Math.max(1, root.totalCols), Math.max(1, root.maxVisibleCols))
    readonly property int firstCol: Math.max(0, root.totalCols - root.numCols)
    readonly property var shownDays: {
        const src = root.daysData ?? []
        if (root.firstCol <= 0)
            return src
        return src.filter(d => d.col >= root.firstCol)
    }
    readonly property var shownMonths: {
        const src = root.monthsData ?? []
        if (root.firstCol <= 0)
            return src
        return src.filter(m => m.col >= root.firstCol)
    }

    readonly property real dayLabelW: root.showDayLabels ? 10 : 0
    readonly property real labelGap: root.showDayLabels ? 4 : 0
    readonly property real headerH: root.showMonthLabels ? 13 : 0
    readonly property real cellGap: root.width >= 500 ? 2.0 : 1.4
    readonly property real availW: Math.max(40, root.width - root.dayLabelW - root.labelGap)
    readonly property real availH: Math.max(24, root.height - root.headerH)
    readonly property real widthCell: (root.availW - (root.numCols - 1) * root.cellGap) / root.numCols
    readonly property real heightCell: (root.availH - 6 * root.cellGap) / 7
    readonly property real cellSize: Math.max(3.0, Math.min(root.widthCell, root.heightCell))
    readonly property real gridW: root.numCols * root.cellSize + (root.numCols - 1) * root.cellGap
    readonly property real gridH: 7 * root.cellSize + 6 * root.cellGap
    readonly property real startX: root.dayLabelW + root.labelGap + Math.max(0, (root.availW - root.gridW) / 2)
    readonly property real startY: Math.max(0, (root.height - (root.headerH + root.gridH)) / 2)

    Item {
        visible: root.loaded && root.showMonthLabels
        x: root.startX
        y: root.startY
        width: root.gridW
        height: 11

        Repeater {
            model: root.shownMonths
            delegate: Text {
                required property var modelData
                readonly property real posX: (modelData.col - root.firstCol) * (root.cellSize + root.cellGap)
                x: posX
                y: 0
                visible: posX < root.gridW - 14
                text: modelData.name
                color: Qt.rgba(1, 1, 1, 0.56)
                font.family: "sans-serif"
                font.pixelSize: 8
                font.bold: true
            }
        }
    }

    Item {
        visible: root.loaded && root.showDayLabels
        x: 0
        y: root.startY + root.headerH
        width: root.dayLabelW
        height: root.gridH

        Repeater {
            model: [
                { name: "M", row: 1 },
                { name: "W", row: 3 },
                { name: "F", row: 5 }
            ]
            delegate: Text {
                required property var modelData
                x: 0
                y: modelData.row * (root.cellSize + root.cellGap) + (root.cellSize - 8) / 2
                text: modelData.name
                color: Qt.rgba(1, 1, 1, 0.52)
                font.family: "sans-serif"
                font.pixelSize: 7
                font.bold: true
            }
        }
    }

    Item {
        visible: root.loaded
        x: root.startX
        y: root.startY + root.headerH
        width: root.gridW
        height: root.gridH

        Repeater {
            model: root.shownDays
            delegate: Item {
                id: cell
                required property var modelData

                readonly property int col: modelData.col - root.firstCol
                readonly property int row: modelData.row
                readonly property int level: modelData.level
                readonly property int count: modelData.count
                readonly property bool isToday: !!modelData.isToday
                readonly property bool isFuture: !!modelData.isFuture
                readonly property real progress: Math.max(0.0, Math.min(1.0, (root.animPhase - cell.col) / 2.2))

                x: cell.col * (root.cellSize + root.cellGap)
                y: cell.row * (root.cellSize + root.cellGap)
                width: root.cellSize
                height: root.cellSize
                opacity: cell.progress
                scale: 0.35 + 0.65 * cell.progress
                z: cellMouse.containsMouse ? 20 : (cell.isToday ? 10 : 1)

                Rectangle {
                    anchors.centerIn: parent
                    width: cellMouse.containsMouse ? parent.width + 3 : parent.width
                    height: cellMouse.containsMouse ? parent.height + 3 : parent.height
                    radius: Math.max(1.2, Math.min(2.2, root.cellSize * 0.22))
                    color: root.colorForLevel(cell.level, cell.isFuture)
                    border.width: (cellMouse.containsMouse || cell.isToday) ? 1.1 : (cell.isFuture ? 0.5 : 0)
                    border.color: cellMouse.containsMouse
                        ? "#ffffff"
                        : (cell.isToday ? root.accentToday : Qt.rgba(1, 1, 1, 0.06))

                    Behavior on width { NumberAnimation { duration: 90 } }
                    Behavior on height { NumberAnimation { duration: 90 } }
                }

                MouseArea {
                    id: cellMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: {
                        root.hoveredDay = {
                            date: cell.modelData.date,
                            count: cell.count,
                            level: cell.level,
                            label: cell.modelData.label,
                            isFuture: cell.isFuture
                        }
                    }
                    onExited: {
                        if (root.hoveredDay && root.hoveredDay.date === cell.modelData.date)
                            root.hoveredDay = null
                    }
                    onClicked: root.dayClicked()
                }
            }
        }
    }
}
