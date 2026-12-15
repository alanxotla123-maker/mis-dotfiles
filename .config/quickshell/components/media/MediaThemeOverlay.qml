import QtQuick
import Qt5Compat.GraphicalEffects

import "../../services"

Item {
    id: root

    property bool active: MediaService.available
    property real cornerRadius: 16
    property bool flatTop: false
    property bool frameEnabled: true
    property bool ambientOnly: false
    property bool burstOnly: false
    property real washOpacity: 0.26
    property real backdropOpacity: 0.46
    property real glitchChance: 0.36
    property real burstIntensity: 1.3

    readonly property bool glitchActive: spiderBurst.glitchActive
    readonly property real glitchX: spiderBurst.glitchX
    readonly property color glitchColorA: spiderBurst.glitchColorA
    readonly property color glitchColorB: spiderBurst.glitchColorB

    Item {
        anchors.fill: parent
        visible: !root.burstOnly && root.active && MediaThemeService.hasPalette && !MediaThemeService.isSpiderVerse
        layer.enabled: root.cornerRadius > 0
        layer.effect: OpacityMask {
            maskSource: Item {
                width: root.width
                height: root.height
                Rectangle {
                    anchors.fill: parent
                    radius: root.cornerRadius
                    topLeftRadius: root.flatTop ? 0 : root.cornerRadius
                    topRightRadius: root.flatTop ? 0 : root.cornerRadius
                }
            }
        }

        Rectangle {
            anchors.fill: parent
            radius: root.cornerRadius
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop {
                    position: 0.0
                    color: Qt.rgba(
                        MediaThemeService.accentColor.r,
                        MediaThemeService.accentColor.g,
                        MediaThemeService.accentColor.b,
                        root.washOpacity
                    )
                }
                GradientStop {
                    position: 0.5
                    color: Qt.rgba(
                        MediaThemeService.secondaryColor.r,
                        MediaThemeService.secondaryColor.g,
                        MediaThemeService.secondaryColor.b,
                        root.washOpacity * 0.55
                    )
                }
                GradientStop {
                    position: 1.0
                    color: Qt.rgba(
                        MediaThemeService.tertiaryColor.r,
                        MediaThemeService.tertiaryColor.g,
                        MediaThemeService.tertiaryColor.b,
                        root.washOpacity * 0.30
                    )
                }
            }
        }

        RadialGradient {
            anchors.fill: parent
            horizontalOffset: -width * 0.34
            verticalOffset: -height * 0.15
            horizontalRadius: width * 0.85
            verticalRadius: height * 1.1
            gradient: Gradient {
                GradientStop {
                    position: 0.0
                    color: Qt.rgba(
                        MediaThemeService.accentColor.r,
                        MediaThemeService.accentColor.g,
                        MediaThemeService.accentColor.b,
                        0.32
                    )
                }
                GradientStop {
                    position: 0.55
                    color: Qt.rgba(
                        MediaThemeService.accentColor.r,
                        MediaThemeService.accentColor.g,
                        MediaThemeService.accentColor.b,
                        0.10
                    )
                }
                GradientStop { position: 1.0; color: "transparent" }
            }
        }

        RadialGradient {
            anchors.fill: parent
            horizontalOffset: width * 0.38
            verticalOffset: height * 0.25
            horizontalRadius: width * 0.80
            verticalRadius: height * 1.05
            gradient: Gradient {
                GradientStop {
                    position: 0.0
                    color: Qt.rgba(
                        MediaThemeService.secondaryColor.r,
                        MediaThemeService.secondaryColor.g,
                        MediaThemeService.secondaryColor.b,
                        0.22
                    )
                }
                GradientStop { position: 1.0; color: "transparent" }
            }
        }

        Rectangle {
            visible: root.frameEnabled
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 18
            anchors.rightMargin: 18
            height: 2
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "transparent" }
                GradientStop { position: 0.3; color: MediaThemeService.accentColor }
                GradientStop { position: 0.7; color: MediaThemeService.secondaryColor }
                GradientStop { position: 1.0; color: "transparent" }
            }
            opacity: 0.75
        }
    }

    SpiderVerseGlitchFx {
        anchors.fill: parent
        visible: !root.burstOnly
        active: !root.burstOnly && root.active && MediaThemeService.isSpiderVerse
        palette: MediaThemeService.hasPalette ? MediaThemeService.palette : []
        ambientEnabled: true
        burstEnabled: false
        backdropSource: MediaThemeService.spiderVerseArtUrl
        backdropOpacity: root.backdropOpacity
        backdropCenterY: MediaThemeService.spiderVerseFilm === "beyond" ? 0.43 : 0.5
        washOpacity: 0.14
        halftoneEnabled: true
        halftoneOpacity: 0.28
        speedLinesEnabled: false
        frameEnabled: root.frameEnabled
        glowsEnabled: true
        cornerRadius: root.cornerRadius
        flatTop: root.flatTop
    }

    SpiderVerseGlitchFx {
        id: spiderBurst
        anchors.fill: parent
        visible: !root.ambientOnly
        active: !root.ambientOnly && root.active && MediaThemeService.isSpiderVerse
        palette: MediaThemeService.hasPalette ? MediaThemeService.palette : []
        ambientEnabled: false
        burstEnabled: true
        posterSource: MediaThemeService.spiderVerseArtUrl
        slicesEnabled: true
        sliceOpacity: 0.65
        glitchChance: root.glitchChance
        burstSteps: 4
        burstIntensity: root.burstIntensity
        cornerRadius: root.cornerRadius
        flatTop: root.flatTop
    }

    DoomKrackleAura {
        anchors.fill: parent
        visible: !root.burstOnly
        active: !root.burstOnly && root.active && MediaThemeService.isDoomsday
        outerBleed: false
        cornerRadius: root.cornerRadius
    }

    MediaSnowFx {
        anchors.fill: parent
        visible: !root.ambientOnly
        active: !root.ambientOnly && root.active && MediaThemeService.isChristmas
        warmGold: MediaThemeService.isPolarExpress
        cornerRadius: root.cornerRadius
    }
}
