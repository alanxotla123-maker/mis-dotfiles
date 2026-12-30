// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   M E D I A   C A R D                                                    │
// │   the player, with room for artwork and transport                        │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯

import QtQuick
import Quickshell
import QtQuick.Layouts
import Quickshell.Widgets

import "../../../theme"
import "../../../services"
import "../../../components"
import "../../../components/media"

Card {
    id: root

    Component.onCompleted: MediaService.subscribe()
    Component.onDestruction: MediaService.release()

    Text {
        anchors.centerIn: parent
        visible: !MediaService.available
        text: "Nothing playing"
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.textMuted
    }

    MediaThemeOverlay {
        anchors.fill: parent
        anchors.margins: -root.padding
        z: 0
        ambientOnly: true
        cornerRadius: root.radius
        washOpacity: 0.16
        backdropOpacity: 0.40
    }

    ColumnLayout {
        anchors.fill: parent
        z: 1
        visible: MediaService.available
        spacing: 11

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            VinylDisc {
                Layout.preferredWidth: 58
                Layout.preferredHeight: 58
                artUrl: MediaThemeService.resolvedArtUrl
                fallbackArtUrl: MediaService.artUrl
                badgeUrl: MediaThemeService.spiderIconUrl
                spinning: MediaService.playing
                accentColor: MediaThemeService.accentColor
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: 2

                GlitchTitle {
                    Layout.fillWidth: true
                    text: MediaService.title
                    maximumLineCount: 2
                    wrapMode: Text.Wrap
                    fontFamily: Theme.fontFamily
                    pixelSize: Theme.fontSizeRegular
                    fontWeight: Font.DemiBold
                    color: Theme.text
                    glitchEnabled: MediaThemeService.isSpiderVerse
                    glitchActive: cardBurst.glitchActive
                    glitchX: cardBurst.glitchX
                    glitchColorA: cardBurst.glitchColorA
                    glitchColorB: cardBurst.glitchColorB
                }

                Text {
                    Layout.fillWidth: true
                    text: MediaService.artist
                    elide: Text.ElideRight
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeSmall
                    color: Theme.textMuted
                }
            }
        }

        Item { Layout.fillHeight: true }

        // Progress, only when the track has a length.
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 3
            visible: MediaService.seekable
            radius: 1.5
            color: Theme.surfaceHoverIn(QsWindow.window)

            Rectangle {
                width: parent.width * MediaService.progress
                height: parent.height
                radius: parent.radius
                color: MediaThemeService.accentColor

                Behavior on width {
                    NumberAnimation { duration: 900; easing.type: Easing.Linear }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            Text {
                text: root.clock(MediaService.position)
                visible: MediaService.seekable
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeLabel
                color: Theme.textMuted
            }

            Item { Layout.fillWidth: true }

            IconButton {
                icon: "󰒮"
                iconSize: 15
                enabled: MediaService.canPrevious
                opacity: MediaService.canPrevious ? 1 : 0.35
                onClicked: MediaService.previous()
            }

            IconButton {
                icon: MediaService.playing ? "󰏤" : "󰐊"
                iconSize: 18
                onClicked: MediaService.toggle()
            }

            IconButton {
                icon: "󰒭"
                iconSize: 15
                enabled: MediaService.canNext
                opacity: MediaService.canNext ? 1 : 0.35
                onClicked: MediaService.next()
            }

            Item { Layout.fillWidth: true }

            Text {
                text: root.clock(MediaService.length)
                visible: MediaService.seekable
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeLabel
                color: Theme.textMuted
            }
        }
    }

    MediaThemeOverlay {
        id: cardBurst
        anchors.fill: parent
        anchors.margins: -root.padding
        z: 2
        burstOnly: true
        cornerRadius: root.radius
    }

    function clock(seconds: real): string {
        const total = Math.max(0, Math.floor(seconds))
        const minutes = Math.floor(total / 60)
        const remainder = total % 60
        return `${minutes}:${remainder < 10 ? "0" : ""}${remainder}`
    }
}
