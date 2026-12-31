pragma ComponentBehavior: Bound

import QtQuick
import Qt5Compat.GraphicalEffects

import "../../services"

Item {
    id: root

    property real cornerRadius: 20
    property real borderWidth: 3
    property bool active: MediaService.available
        && (MediaThemeService.hasPalette || MediaThemeService.hasSpecialTheme)
        && !SettingsService.gameMode
    property bool playing: MediaService.playing

    readonly property bool spiderGlitch: root.active && root.playing && MediaThemeService.isSpiderVerse

    readonly property color basePrimary: MediaThemeService.targetPrimary
    readonly property color baseSecondary: MediaThemeService.targetSecondary
    readonly property color baseTertiary: MediaThemeService.targetTertiary

    property bool glitchOn: false
    property int glitchStepsLeft: 0
    property int glitchFrame: 0
    property real glitchAngle: 0

    readonly property var glitchPalettes: [
        ["#ff2d8f", "#00e5ff", "#080312", "#ff2d8f"],
        ["#00e5ff", "#ffffff", "#ff006e", "#00e5ff"],
        ["#ff006e", "#39ff14", "#05010a", "#00e5ff"],
        ["#ffffff", "#ff2d8f", "#00e5ff", "#07030f"]
    ]

    readonly property color stop0: root.glitchOn
        ? root.glitchPalettes[root.glitchFrame % root.glitchPalettes.length][0]
        : root.basePrimary
    readonly property color stop1: root.glitchOn
        ? root.glitchPalettes[root.glitchFrame % root.glitchPalettes.length][1]
        : Qt.lighter(root.baseSecondary, 1.38)
    readonly property color stop2: root.glitchOn
        ? root.glitchPalettes[root.glitchFrame % root.glitchPalettes.length][2]
        : Qt.darker(root.basePrimary, 3.0)
    readonly property color stop3: root.glitchOn
        ? root.glitchPalettes[root.glitchFrame % root.glitchPalettes.length][3]
        : root.baseTertiary

    readonly property real diag: Math.ceil(Math.sqrt(root.width * root.width + root.height * root.height)) + 8

    visible: root.active && root.width > 0 && root.height > 0

    function scheduleNextBurst(): void {
        glitchIdle.interval = 900 + Math.floor(Math.random() * 1400)
        glitchIdle.restart()
    }

    function startGlitchBurst(): void {
        if (!root.spiderGlitch || !root.visible)
            return
        root.glitchStepsLeft = 3 + Math.floor(Math.random() * 2)
        root.glitchFrame = Math.floor(Math.random() * root.glitchPalettes.length)
        glitchStep.interval = 1
        glitchStep.restart()
    }

    Timer {
        id: glitchIdle
        interval: 1400
        repeat: false
        running: root.spiderGlitch && root.visible
        onTriggered: root.startGlitchBurst()
    }

    Timer {
        id: glitchStep
        interval: 65
        repeat: false
        onTriggered: {
            if (!root.spiderGlitch || !root.visible || root.glitchStepsLeft <= 0) {
                root.glitchOn = false
                root.glitchStepsLeft = 0
                if (root.spiderGlitch && root.visible)
                    root.scheduleNextBurst()
                return
            }
            root.glitchOn = true
            root.glitchFrame += 1
            root.glitchAngle = Math.floor(Math.random() * 360)
            root.glitchStepsLeft -= 1
            glitchStep.interval = 50 + Math.floor(Math.random() * 45)
            glitchStep.restart()
        }
    }

    onSpiderGlitchChanged: {
        glitchStep.stop()
        root.glitchOn = false
        root.glitchStepsLeft = 0
        if (root.spiderGlitch && root.visible)
            root.scheduleNextBurst()
        else
            glitchIdle.stop()
    }

    Item {
        id: ringMask
        anchors.fill: parent
        visible: false
        layer.enabled: true

        Rectangle {
            anchors.fill: parent
            radius: root.cornerRadius
            color: "transparent"
            border.width: root.borderWidth
            border.color: "white"
        }
    }

    Item {
        anchors.fill: parent
        opacity: root.playing ? 1.0 : 0.72
        Behavior on opacity { NumberAnimation { duration: 220 } }

        layer.enabled: true
        layer.effect: OpacityMask {
            maskSource: ringMask
        }

        ConicalGradient {
            id: grad
            anchors.centerIn: parent
            width: root.diag
            height: root.diag
            angle: root.glitchOn ? root.glitchAngle : spinAngle

            property real spinAngle: 45

            NumberAnimation on spinAngle {
                running: root.active && root.playing && root.visible && !root.glitchOn
                loops: Animation.Infinite
                from: 0
                to: 360
                duration: 3000
            }

            gradient: Gradient {
                GradientStop { position: 0.00; color: root.stop0 }
                GradientStop { position: 0.25; color: root.stop1 }
                GradientStop { position: 0.50; color: root.stop2 }
                GradientStop { position: 0.75; color: root.stop3 }
                GradientStop { position: 1.00; color: root.stop0 }
            }
        }
    }
}
