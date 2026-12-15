pragma ComponentBehavior: Bound

import QtQuick
import Qt5Compat.GraphicalEffects
import Quickshell

import "../../theme"
import "../../services"
import "../../components/media"

Item {
    id: root

    property string family: "4x2"
    property var ink: DesktopService.inkFor(null)
    // Spider-Man: Beyond the Spider-Verse release date (June 18, 2027 00:00 local time)
    property date targetDate: new Date(2027, 5, 18, 0, 0, 0)

    readonly property var posterPool: [
        "file://" + Quickshell.shellPath("assets/media/spiderverse-bg.jpg"),
        "file://" + Quickshell.shellPath("assets/media/beyond-spiderverse-bg.jpg")
    ]
    property int posterIndex: 0
    readonly property string posterPath: root.posterPool[root.posterIndex]

    property int months: 0
    property int days: 0
    property int hours: 0
    property int minutes: 0
    property int seconds: 0
    property bool eventPassed: false

    readonly property bool glitchActive: svFx.glitchActive
    readonly property bool altGlitchPalette: svFx.altGlitchPalette
    readonly property real glitchX: svFx.glitchX
    readonly property real glitchY: svFx.glitchY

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

    function pad2(n: int): string {
        return (n < 10 ? "0" : "") + Math.max(0, n)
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
            root.eventPassed = true
            return
        }

        root.eventPassed = false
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

    Item {
        anchors.fill: parent
        z: 0

        RectangularGlow {
            width: parent.width * 0.55
            height: parent.height * 0.72
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            glowRadius: 22
            spread: 0.04
            color: Qt.rgba(255 / 255, 45 / 255, 85 / 255, 0.24)
            cornerRadius: 24
        }

        RectangularGlow {
            width: parent.width * 0.55
            height: parent.height * 0.72
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            glowRadius: 22
            spread: 0.04
            color: Qt.rgba(0 / 255, 229 / 255, 255 / 255, 0.22)
            cornerRadius: 24
        }
    }

    Rectangle {
        id: cardBody
        anchors.fill: parent
        z: 1
        radius: 20
        color: "#090812"
        border.color: "#05070d"
        border.width: 2
        clip: true

        SpiderVerseGlitchFx {
            anchors.fill: parent
            z: 0
            active: root.visible
            isLive: root.visible
            ambientEnabled: true
            burstEnabled: false
            backdropSource: root.posterPath
            backdropOpacity: 0.66
            tintOpacity: 0.36
            washOpacity: 0.14
            halftoneEnabled: true
            halftoneOpacity: 0.34
            frameEnabled: true
            glowsEnabled: true
            cornerRadius: cardBody.radius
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
                text: "SPIDER-VERSE · JUNE 18, 2027"
                color: Qt.rgba(1, 1, 1, 0.80)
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
            spacing: root.height > 180 ? 12 : 7
            z: 3
            width: parent.width - 20
            transform: Translate {
                x: root.glitchActive ? root.glitchX * 0.55 : 0
                y: root.glitchActive ? root.glitchY * 0.45 : 0
            }

            Item {
                anchors.horizontalCenter: parent.horizontalCenter
                width: titleMain.implicitWidth
                height: titleMain.implicitHeight

                Text {
                    x: root.glitchActive ? root.glitchX : 1.5
                    text: "BEYOND THE SPIDER-VERSE"
                    color: root.altGlitchPalette ? "#facc15" : "#00e5ff"
                    opacity: root.glitchActive ? 0.85 : 0.45
                    font.family: Theme.fontFamily
                    font.pixelSize: root.width >= 380 ? 13 : 11
                    font.weight: Font.Black
                    font.italic: true
                    font.letterSpacing: 2.0
                }

                Text {
                    x: root.glitchActive ? -root.glitchX : -1.5
                    text: "BEYOND THE SPIDER-VERSE"
                    color: root.altGlitchPalette ? "#a855f7" : "#ff2d55"
                    opacity: root.glitchActive ? 0.85 : 0.45
                    font.family: Theme.fontFamily
                    font.pixelSize: root.width >= 380 ? 13 : 11
                    font.weight: Font.Black
                    font.italic: true
                    font.letterSpacing: 2.0
                }

                Text {
                    id: titleMain
                    text: "BEYOND THE SPIDER-VERSE"
                    color: "#ffffff"
                    font.family: Theme.fontFamily
                    font.pixelSize: root.width >= 380 ? 13 : 11
                    font.weight: Font.Black
                    font.italic: true
                    font.letterSpacing: 2.0
                    style: Text.Outline
                    styleColor: "#05070d"
                }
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

                                Text {
                                    visible: root.glitchActive
                                    x: -Math.abs(root.glitchX) * 1.15
                                    y: -1
                                    text: modelData.val
                                    font.family: Theme.fontFamily
                                    font.pixelSize: root.digitSize
                                    font.weight: Font.Black
                                    font.features: { "tnum": 1 }
                                    color: root.altGlitchPalette ? "#a855f7" : "#ff2d55"
                                    opacity: 0.72
                                }

                                Text {
                                    visible: root.glitchActive
                                    x: Math.abs(root.glitchX) * 1.15
                                    y: 1
                                    text: modelData.val
                                    font.family: Theme.fontFamily
                                    font.pixelSize: root.digitSize
                                    font.weight: Font.Black
                                    font.features: { "tnum": 1 }
                                    color: root.altGlitchPalette ? "#facc15" : "#00e5ff"
                                    opacity: 0.72
                                }

                                FallingDigits {
                                    id: segDigits
                                    anchors.centerIn: parent
                                    value: modelData.val
                                    fontFamily: Theme.fontFamily
                                    pixelSize: root.digitSize
                                    fontWeight: Font.Black
                                    textColor: "#ffffff"
                                    textStyle: Text.Outline
                                    styleColor: "#05070d"
                                }
                            }

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: modelData.lbl
                                font.family: Theme.fontFamily
                                font.pixelSize: root.width >= 380 ? 9 : 8
                                font.weight: Font.Black
                                font.letterSpacing: 1.0
                                color: "#ffffff"
                                opacity: 0.85
                                style: Text.Outline
                                styleColor: "#05070d"
                            }
                        }

                        Text {
                            visible: index < 4
                            text: ":"
                            font.family: Theme.fontFamily
                            font.pixelSize: Math.round(root.digitSize * 0.72)
                            font.weight: Font.Black
                            color: "#ffffff"
                            style: Text.Outline
                            styleColor: "#05070d"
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
            text: "IN THEATERS NOW"
            color: "#ffffff"
            font.family: Theme.fontFamily
            font.pixelSize: root.width >= 380 ? 22 : 17
            font.weight: Font.Black
            font.italic: true
            font.letterSpacing: 3.0
            style: Text.Outline
            styleColor: "#05070d"
        }

        SpiderVerseGlitchFx {
            id: svFx
            anchors.fill: parent
            z: 5
            active: root.visible
            isLive: root.visible
            ambientEnabled: false
            burstEnabled: true
            posterSource: root.posterPath
            slicesEnabled: true
            sliceOpacity: 0.72
            glitchChance: MediaThemeService.isSpiderVerse ? 0.52 : 0.28
            burstSteps: 3
            burstIntensity: 1.05
            cornerRadius: cardBody.radius
        }

        MouseArea {
            anchors.fill: parent
            enabled: !DesktopService.editing
            cursorShape: Qt.PointingHandCursor
            z: 6
            onClicked: root.posterIndex = (root.posterIndex + 1) % root.posterPool.length
        }
    }
}
