pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

import "../../theme"
import "../../services"
import "../../components/github"

Item {
    id: root

    property var ink: DesktopService.inkFor(null)
    property string family: "4x2"

    readonly property bool isCompact: root.family === "2x2"
    readonly property string username: SettingsService.githubUser.trim().replace(/^@/, "")
    property int currentYear: new Date().getFullYear()
    property int totalContributions: 0
    property int currentMonthCount: 0
    property string currentMonthName: Qt.formatDate(new Date(), "MMM").toUpperCase()
    property int currentStreak: 0
    property int longestStreak: 0
    property int totalCols: 53
    property var monthsData: []
    property var daysData: []
    property bool isLoading: false
    property bool loaded: false
    property bool unavailable: false
    property real animPhase: 0.0

    NumberAnimation {
        id: cascadeAnim
        target: root
        property: "animPhase"
        from: 0.0
        to: 56.0
        duration: 850
        easing.type: Easing.OutCubic
    }

    function refreshData(force: bool): void {
        if (root.username === "") {
            root.loaded = false
            root.unavailable = true
            root.isLoading = false
            return
        }
        root.isLoading = true
        const action = force ? "fetch" : "get"
        ghProc.command = [
            "python3",
            Quickshell.shellPath("scripts/github-contributions.py"),
            action,
            root.username,
            String(root.currentYear)
        ]
        ghProc.running = false
        ghProc.running = true
    }

    Process {
        id: ghProc
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                root.isLoading = false
                const txt = text.trim()
                if (!txt || !txt.startsWith("{"))
                    return
                try {
                    const d = JSON.parse(txt)
                    if (d.available !== true) {
                        if (!root.loaded)
                            root.unavailable = true
                        return
                    }
                    root.unavailable = false
                    root.totalContributions = d.total ?? 0
                    root.currentMonthCount = d.currentMonthCount ?? 0
                    root.currentMonthName = d.currentMonthName ?? root.currentMonthName
                    root.currentStreak = d.currentStreak ?? 0
                    root.longestStreak = d.longestStreak ?? 0
                    root.totalCols = d.totalCols ?? 53
                    root.monthsData = d.months ?? []
                    root.daysData = d.days ?? []
                    root.loaded = true
                    root.animPhase = 0.0
                    cascadeAnim.restart()
                } catch (err) {
                    console.warn("[ERROR] GitHub contributions parse:", err)
                }
            }
        }
        onExited: root.isLoading = false
    }

    Connections {
        target: SettingsService
        function onGithubUserChanged(): void { root.refreshData(true) }
    }

    Timer {
        interval: 1800000
        repeat: true
        running: root.visible && root.username !== ""
        onTriggered: root.refreshData(true)
    }

    Component.onCompleted: root.refreshData(false)

    // Dynamic wallpaper-tinted frosted card matching Fer's WidgetThemeBackdrop.
    Rectangle {
        id: card
        anchors.fill: parent
        radius: 20
        clip: true
        gradient: Gradient {
            GradientStop {
                position: 0.0
                color: Qt.rgba(
                    Math.min(1, Theme.accent.r * 0.42 + 0.06),
                    Math.min(1, Theme.accent.g * 0.42 + 0.07),
                    Math.min(1, Theme.accent.b * 0.42 + 0.09),
                    0.72
                )
            }
            GradientStop {
                position: 1.0
                color: Qt.rgba(
                    Math.min(1, Theme.accent.r * 0.18 + 0.03),
                    Math.min(1, Theme.accent.g * 0.18 + 0.04),
                    Math.min(1, Theme.accent.b * 0.18 + 0.06),
                    0.82
                )
            }
        }
        border.width: 1
        border.color: Qt.rgba(
            Math.min(1, Theme.accent.r * 0.45 + 0.38),
            Math.min(1, Theme.accent.g * 0.45 + 0.40),
            Math.min(1, Theme.accent.b * 0.45 + 0.44),
            0.42
        )

        MouseArea {
            anchors.fill: parent
            enabled: !DesktopService.editing
            onClicked: root.refreshData(true)
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.topMargin: root.isCompact ? 10 : 12
            anchors.bottomMargin: root.isCompact ? 10 : 11
            anchors.leftMargin: root.isCompact ? 10 : 12
            anchors.rightMargin: root.isCompact ? 10 : 12
            spacing: root.isCompact ? 6 : 7

            GithubHeader {
                Layout.fillWidth: true
                Layout.preferredHeight: root.isCompact ? 32 : 40
                username: root.username
                currentYear: root.currentYear
                totalContributions: root.totalContributions
                currentMonthCount: root.currentMonthCount
                currentMonthName: root.currentMonthName
                isLoading: root.isLoading
                loaded: root.loaded
                compact: root.isCompact
                onRefreshRequested: root.refreshData(true)
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                color: Qt.rgba(1, 1, 1, 0.09)
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                GithubWallGrid {
                    id: wall
                    anchors.fill: parent
                    visible: root.loaded
                    daysData: root.daysData
                    monthsData: root.monthsData
                    totalCols: root.totalCols
                    animPhase: root.animPhase
                    loaded: root.loaded
                    showDayLabels: !root.isCompact
                    showMonthLabels: !root.isCompact
                    maxVisibleCols: root.isCompact ? 16 : 53
                    onDayClicked: root.refreshData(true)
                }

                Text {
                    anchors.centerIn: parent
                    width: parent.width - 12
                    visible: !root.loaded
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    text: root.username === ""
                        ? "Set githubUser in settings"
                        : (root.unavailable ? "GitHub unreachable" : "Loading contributions...")
                    color: Qt.rgba(1, 1, 1, 0.65)
                    font.family: "sans-serif"
                    font.pixelSize: 11
                }
            }

            RowLayout {
                visible: root.family === "4x4" && root.loaded
                Layout.fillWidth: true
                Layout.preferredHeight: 40
                spacing: 8

                Repeater {
                    model: [
                        { label: "CURRENT STREAK", value: root.currentStreak + "d" },
                        { label: "LONGEST STREAK", value: root.longestStreak + "d" },
                        { label: root.currentMonthName + " TOTAL", value: String(root.currentMonthCount) }
                    ]
                    delegate: Rectangle {
                        required property var modelData
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 9
                        color: Qt.rgba(1, 1, 1, 0.05)
                        border.width: 1
                        border.color: Qt.rgba(1, 1, 1, 0.12)

                        Column {
                            anchors.centerIn: parent
                            spacing: 1

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: modelData.value
                                color: "#ffffff"
                                font.family: "sans-serif"
                                font.pixelSize: 14
                                font.bold: true
                            }

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: modelData.label
                                color: Qt.rgba(1, 1, 1, 0.56)
                                font.family: "sans-serif"
                                font.pixelSize: 7
                                font.bold: true
                            }
                        }
                    }
                }
            }

            GithubFooter {
                visible: !root.isCompact
                Layout.fillWidth: true
                Layout.preferredHeight: 15
                hoveredDay: wall.hoveredDay
                currentStreak: root.currentStreak
                longestStreak: root.longestStreak
                loaded: root.loaded
                showStreaks: root.family !== "4x4"
            }
        }
    }
}
