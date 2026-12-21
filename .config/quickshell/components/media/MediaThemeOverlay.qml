import QtQuick

import "../../services"

Item {
    id: root

    property bool active: MediaService.available
    property real cornerRadius: 16
    property bool flatTop: false
    property bool frameEnabled: true
    property bool ambientOnly: false
    property bool burstOnly: false
    property real washOpacity: 0.22
    property real backdropOpacity: 0.42
    property real glitchChance: 0.32
    property real burstIntensity: 1.05

    readonly property bool spiderActive: root.active && MediaThemeService.isSpiderVerse
    readonly property bool doomActive: root.active && MediaThemeService.isDoomsday
    readonly property bool snowActive: root.active && MediaThemeService.isChristmas

    readonly property bool glitchActive: spiderBurstLoader.item ? spiderBurstLoader.item.glitchActive : false
    readonly property real glitchX: spiderBurstLoader.item ? spiderBurstLoader.item.glitchX : 0
    readonly property color glitchColorA: spiderBurstLoader.item ? spiderBurstLoader.item.glitchColorA : "#00e5ff"
    readonly property color glitchColorB: spiderBurstLoader.item ? spiderBurstLoader.item.glitchColorB : "#ff2d8f"

    // Clamp bright/white cover accents so dark cards never wash out white text.
    function safeTint(c) {
        const lum = 0.299 * c.r + 0.587 * c.g + 0.114 * c.b
        if (lum <= 0.55 || lum <= 0.001)
            return c
        const f = 0.55 / lum
        return Qt.rgba(c.r * f, c.g * f, c.b * f, 1)
    }

    readonly property color tintA: root.safeTint(MediaThemeService.accentColor)
    readonly property color tintB: root.safeTint(MediaThemeService.secondaryColor)
    readonly property color tintC: root.safeTint(MediaThemeService.tertiaryColor)

    // Native SceneGraph rounded gradient: zero offscreen FBO reallocation during island morph.
    Rectangle {
        anchors.fill: parent
        visible: !root.burstOnly && root.active && MediaThemeService.hasPalette && !root.spiderActive
        radius: root.cornerRadius
        topLeftRadius: root.flatTop ? 0 : root.cornerRadius
        topRightRadius: root.flatTop ? 0 : root.cornerRadius
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop {
                position: 0.0
                color: Qt.rgba(root.tintA.r, root.tintA.g, root.tintA.b, root.washOpacity)
            }
            GradientStop {
                position: 0.52
                color: Qt.rgba(root.tintB.r, root.tintB.g, root.tintB.b, root.washOpacity * 0.50)
            }
            GradientStop {
                position: 1.0
                color: Qt.rgba(root.tintC.r, root.tintC.g, root.tintC.b, root.washOpacity * 0.22)
            }
        }
    }

    Rectangle {
        visible: !root.burstOnly && root.frameEnabled && root.active && MediaThemeService.hasPalette && !root.spiderActive
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 18
        anchors.rightMargin: 18
        height: 1.5
        opacity: 0.70
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 0.3; color: MediaThemeService.accentColor }
            GradientStop { position: 0.7; color: MediaThemeService.secondaryColor }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }

    // Lazy-loaded special FX: zero overhead when playing normal songs.
    Loader {
        anchors.fill: parent
        active: !root.burstOnly && root.spiderActive
        sourceComponent: SpiderVerseGlitchFx {
            active: true
            palette: MediaThemeService.hasPalette ? MediaThemeService.palette : []
            ambientEnabled: true
            burstEnabled: false
            backdropSource: MediaThemeService.spiderVerseArtUrl
            backdropOpacity: root.backdropOpacity
            backdropCenterY: MediaThemeService.spiderVerseFilm === "beyond" ? 0.43 : 0.5
            washOpacity: 0.14
            halftoneEnabled: true
            halftoneOpacity: 0.24
            speedLinesEnabled: false
            frameEnabled: root.frameEnabled
            glowsEnabled: false
            cornerRadius: root.cornerRadius
            flatTop: root.flatTop
        }
    }

    Loader {
        id: spiderBurstLoader
        anchors.fill: parent
        active: !root.ambientOnly && root.spiderActive
        sourceComponent: SpiderVerseGlitchFx {
            active: true
            palette: MediaThemeService.hasPalette ? MediaThemeService.palette : []
            ambientEnabled: false
            burstEnabled: true
            posterSource: MediaThemeService.spiderVerseArtUrl
            slicesEnabled: true
            sliceOpacity: 0.62
            glitchChance: root.glitchChance
            burstSteps: 3
            burstIntensity: root.burstIntensity
            cornerRadius: root.cornerRadius
            flatTop: root.flatTop
        }
    }

    Loader {
        anchors.fill: parent
        active: !root.burstOnly && root.doomActive
        sourceComponent: DoomKrackleAura {
            active: true
            outerBleed: false
            cornerRadius: root.cornerRadius
        }
    }

    Loader {
        anchors.fill: parent
        active: !root.ambientOnly && root.snowActive
        sourceComponent: MediaSnowFx {
            active: true
            warmGold: MediaThemeService.isPolarExpress
            cornerRadius: root.cornerRadius
        }
    }
}
