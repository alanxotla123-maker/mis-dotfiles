pragma ComponentBehavior: Bound

import QtQuick
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Hyprland

import "../../theme"
import "../../services"
import "../../components/media"

Item {
    id: root

    property string family: "4x2"
    property var ink: DesktopService.inkFor(null)
    // Avengers: Doomsday release date (Dec 18, 2026 00:00 local time)
    property date targetDate: new Date(2026, 11, 18, 0, 0, 0)

    readonly property var posterPool: [
        "file://" + Quickshell.shellPath("assets/doomsday/doomsday-desktop.jpg"),
        "file://" + Quickshell.shellPath("assets/doomsday/doom-christmas.jpeg"),
        "file://" + Quickshell.shellPath("assets/doomsday/doom-mask.jpeg"),
        "file://" + Quickshell.shellPath("assets/doomsday/doomsday.jpg")
    ]
    readonly property var posterAlignTop: [false, false, true, false]
    property int posterIndex: 0
    property string posterShownOn: "A"
    readonly property bool christmasPosterShown: root.posterIndex === 1

    property int months: 0
    property int days: 0
    property int hours: 0
    property int minutes: 0
    property int seconds: 0
    property bool eventPassed: false
    property real remainingHours: 720.0

    readonly property real auraIntensity: {
        if (root.eventPassed)
            return 1.0
        const h = root.remainingHours
        if (h >= 720)
            return 0.35
        if (h >= 168)
            return 0.35 + 0.35 * (1.0 - (h - 168) / (720 - 168))
        if (h >= 24)
            return 0.70 + 0.22 * (1.0 - (h - 24) / (168 - 24))
        return 0.92 + 0.08 * (1.0 - Math.max(0, h) / 24.0)
    }

    property int lastWorkspaceId: -1
    readonly property int currentWorkspaceId: (Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.id !== undefined)
        ? Hyprland.focusedWorkspace.id : -1

    onCurrentWorkspaceIdChanged: {
        if (root.lastWorkspaceId !== -1 && root.currentWorkspaceId !== root.lastWorkspaceId)
            root.rotatePoster()
        root.lastWorkspaceId = root.currentWorkspaceId
    }

    function pad2(n: int): string {
        return (n < 10 ? "0" : "") + Math.max(0, n)
    }

    function rotatePoster(): void {
        const next = (root.posterIndex + 1) % root.posterPool.length
        const nxt = root.posterShownOn === "A" ? posterImgB : posterImgA
        const cur = root.posterShownOn === "A" ? posterImgA : posterImgB
        nxt.source = root.posterPool[next]
        nxt.verticalAlignment = root.posterAlignTop[next] ? Image.AlignTop : Image.AlignVCenter
        nxt.opacity = 0.74
        cur.opacity = 0.0
        root.posterShownOn = root.posterShownOn === "A" ? "B" : "A"
        root.posterIndex = next
    }

    function updateCountdown(): void {
        const target = root.targetDate
        const now = new Date()

        if (target.getTime() <= now.getTime()) {
            root.months = 0
            root.days = 0
            root.hours = 0
            root.minutes = 0
            root.seconds = 0
            root.remainingHours = 0
            root.eventPassed = true
            return
        }

        root.eventPassed = false
        root.remainingHours = Math.max(0, (target.getTime() - now.getTime()) / 3600000.0)

        const yDiff = target.getFullYear() - now.getFullYear()
        let mDiff = target.getMonth() - now.getMonth() + yDiff * 12

        let anchor = new Date(now.getTime())
        anchor.setFullYear(now.getFullYear() + Math.floor((now.getMonth() + mDiff) / 12))
        anchor.setMonth(((now.getMonth() + mDiff) % 12 + 12) % 12)

        if (anchor.getTime() > target.getTime()) {
            mDiff--
            anchor = new Date(now.getTime())
            const targetMonthIndex = now.getMonth() + mDiff
            anchor.setFullYear(now.getFullYear() + Math.floor(targetMonthIndex / 12))
            anchor.setMonth(((targetMonthIndex % 12) + 12) % 12)
        }

        const diffSecs = Math.floor((target.getTime() - anchor.getTime()) / 1000)
        root.months = Math.max(0, mDiff)
        root.days = Math.max(0, Math.floor(diffSecs / 86400))
        root.hours = Math.max(0, Math.floor(diffSecs / 3600) % 24)
        root.minutes = Math.max(0, Math.floor(diffSecs / 60) % 60)
        root.seconds = Math.max(0, diffSecs % 60)
    }

    Timer {
        interval: 1000
        running: root.visible
        repeat: true
        onTriggered: root.updateCountdown()
    }

    Component.onCompleted: root.updateCountdown()

    readonly property int digitSize: {
        if (root.width >= 580)
            return 44
        if (root.width >= 380)
            return 32
        if (root.width >= 290)
            return 24
        return 19
    }
    readonly property int segSpacing: root.width >= 380 ? 12 : (root.width >= 290 ? 8 : 5)

    DoomKrackleAura {
        anchors.fill: parent
        z: 0
        active: root.visible
        outerBleed: true
        cornerRadius: 20
        auraIntensity: root.auraIntensity
    }

    Rectangle {
        id: cardBody
        anchors.fill: parent
        z: 1
        radius: 20
        color: "#090a0f"
        border.color: Qt.rgba(16 / 255, 185 / 255, 129 / 255, 0.25 + root.auraIntensity * 0.28)
        border.width: 1
        clip: true

        Item {
            anchors.fill: parent
            layer.enabled: true
            layer.effect: OpacityMask {
                maskSource: Rectangle {
                    width: cardBody.width
                    height: cardBody.height
                    radius: cardBody.radius
                }
            }

            Image {
                id: posterImgA
                anchors.fill: parent
                source: root.posterPool[0]
                fillMode: Image.PreserveAspectCrop
                verticalAlignment: Image.AlignVCenter
                asynchronous: true
                smooth: true
                opacity: 0.74
                Behavior on opacity { NumberAnimation { duration: 1000; easing.type: Easing.InOutQuad } }
            }

            Image {
                id: posterImgB
                anchors.fill: parent
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                smooth: true
                opacity: 0.0
                Behavior on opacity { NumberAnimation { duration: 1000; easing.type: Easing.InOutQuad } }
            }

            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    orientation: Gradient.Vertical
                    GradientStop { position: 0.0; color: Qt.rgba(0.02, 0.03, 0.04, 0.20) }
                    GradientStop { position: 0.50; color: Qt.rgba(0.01, 0.02, 0.03, 0.36) }
                    GradientStop { position: 1.0; color: Qt.rgba(0.01, 0.02, 0.02, 0.62) }
                }
            }
        }

        MediaSnowFx {
            anchors.fill: parent
            z: 2
            active: root.visible && root.christmasPosterShown
            warmGold: false
            cornerRadius: cardBody.radius
            flakeCount: 44
        }

        Rectangle {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            height: 1.5
            z: 2
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "transparent" }
                GradientStop { position: 0.25; color: Qt.rgba(16 / 255, 185 / 255, 129 / 255, 0.28 + root.auraIntensity * 0.24) }
                GradientStop { position: 0.50; color: Qt.rgba(16 / 255, 185 / 255, 129 / 255, 0.48 + root.auraIntensity * 0.32) }
                GradientStop { position: 0.75; color: Qt.rgba(16 / 255, 185 / 255, 129 / 255, 0.28 + root.auraIntensity * 0.24) }
                GradientStop { position: 1.0; color: "transparent" }
            }
        }

        Row {
            x: 16
            y: 14
            width: parent.width - 32
            spacing: 8
            z: 3

            Image {
                source: "file://" + Quickshell.shellPath("assets/doomsday/marvel.svg")
                width: 38
                height: 15
                fillMode: Image.PreserveAspectFit
                anchors.verticalCenter: parent.verticalCenter
                smooth: true
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "STUDIOS · CINEMA PREMIERE"
                color: Qt.rgba(1, 1, 1, 0.78)
                font.family: Theme.fontFamily
                font.pixelSize: 10
                font.weight: Font.Bold
                font.letterSpacing: 1.2
                elide: Text.ElideRight
            }
        }

        Column {
            visible: !root.eventPassed
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 12
            spacing: root.height > 180 ? 14 : 8
            z: 3
            width: parent.width - 20

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "DOOMSDAY IS COMING"
                color: "#ffffff"
                font.family: Theme.fontFamily
                font.pixelSize: root.width >= 380 ? 13 : 11
                font.weight: Font.Black
                font.letterSpacing: 2.2
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: root.segSpacing

                Repeater {
                    model: [
                        { lbl: "MONTHS", val: root.pad2(root.months) },
                        { lbl: "DAYS",   val: root.pad2(root.days) },
                        { lbl: "HOURS",  val: root.pad2(root.hours) },
                        { lbl: "MIN",    val: root.pad2(root.minutes) },
                        { lbl: "SEC",    val: root.pad2(root.seconds) }
                    ]

                    delegate: Row {
                        required property var modelData
                        required property int index
                        spacing: root.segSpacing

                        Column {
                            spacing: 2

                            Item {
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: segDigits.implicitWidth
                                height: segDigits.implicitHeight

                                FallingDigits {
                                    id: segDigits
                                    anchors.centerIn: parent
                                    value: modelData.val
                                    fontFamily: Theme.fontFamily
                                    pixelSize: root.digitSize
                                    fontWeight: Font.Bold
                                    textColor: "#ffffff"
                                }
                            }

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: modelData.lbl
                                font.family: Theme.fontFamily
                                font.pixelSize: root.width >= 380 ? 9 : 8
                                font.weight: Font.Bold
                                font.letterSpacing: 1.0
                                color: Qt.rgba(1, 1, 1, 0.78)
                            }
                        }

                        Text {
                            visible: index < 4
                            text: ":"
                            font.family: Theme.fontFamily
                            font.pixelSize: Math.round(root.digitSize * 0.72)
                            font.weight: Font.Bold
                            color: Qt.rgba(1, 1, 1, 0.45)
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.verticalCenterOffset: -7
                        }
                    }
                }
            }
        }

        Text {
            visible: root.eventPassed
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 10
            width: parent.width - 32
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            z: 3
            text: "DOOMSDAY IS HERE"
            color: "#ffffff"
            font.family: Theme.fontFamily
            font.pixelSize: root.width >= 380 ? 24 : 18
            font.weight: Font.Black
            font.letterSpacing: 3.2
        }

        MouseArea {
            anchors.fill: parent
            enabled: !DesktopService.editing
            cursorShape: Qt.PointingHandCursor
            z: 5
            onClicked: root.rotatePoster()
        }
    }
}
