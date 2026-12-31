// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   L Y R I C S   F A C E                                                  │
// │   the lyrics of what is playing, and nothing else                        │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects

import "../../theme"
import "../../services"
import "../../components/media"

// Only the words, the same in every theme: the player is its own widget. In
// every family the lines running past, with the sung one held in the middle
// and the ones around it fading; the type follows the room. With no line to
// show, the reason, where the lines would be.
Item {
    id: root

    property string family: "4x2"
    property var ink: DesktopService.inkFor(null)

    readonly property int padding: root.width > 300 ? 22 : 18
    readonly property int size: root.family === "2x2" ? 16
        : root.family === "8x2" ? 22
        : root.family === "4x4" ? 21 : 19

    Component.onCompleted: LyricsService.subscribe()
    Component.onDestruction: LyricsService.release()

    LyricsTranslator {
        id: translator
    }

    HoverHandler {
        id: cardHover
        enabled: !DesktopService.editing
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.desktopRadius
        color: "#0b0f19"
    }

    // ── THE LINES ───────────────────────────────────────────────────────────

    Column {
        anchors.centerIn: lines
        spacing: 10
        visible: LyricsService.loading

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 7

            Repeater {
                model: 3
                Rectangle {
                    required property int index
                    width: 8
                    height: 8
                    radius: 4
                    color: (MediaThemeService.hasSpecialTheme || MediaThemeService.hasPalette)
                        ? MediaThemeService.accentColor : "#ffffff"

                    SequentialAnimation on opacity {
                        running: LyricsService.loading && root.visible
                        loops: Animation.Infinite
                        PauseAnimation { duration: index * 140 }
                        NumberAnimation { from: 0.25; to: 1.0; duration: 360; easing.type: Easing.InOutSine }
                        NumberAnimation { from: 1.0; to: 0.25; duration: 360; easing.type: Easing.InOutSine }
                    }

                    SequentialAnimation on scale {
                        running: LyricsService.loading && root.visible
                        loops: Animation.Infinite
                        PauseAnimation { duration: index * 140 }
                        NumberAnimation { from: 0.72; to: 1.18; duration: 360; easing.type: Easing.InOutSine }
                        NumberAnimation { from: 1.18; to: 0.72; duration: 360; easing.type: Easing.InOutSine }
                    }
                }
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Buscando letra"
            font.family: Theme.fontFamily
            font.pixelSize: 12
            font.weight: Font.Medium
            color: Qt.rgba(1, 1, 1, 0.56)
        }
    }

    Text {
        anchors.centerIn: lines
        width: lines.width
        visible: !LyricsService.loading && (!LyricsService.available || LyricsService.instrumental)
        // Silent with nothing playing, except while arranging, so it can be found.
        text: LyricsService.status !== "" ? Tr.t(LyricsService.status)
            : DesktopService.editing && !MediaService.available ? Tr.t("Nothing playing") : ""
        wrapMode: Text.Wrap
        horizontalAlignment: Text.AlignHCenter
        font.family: Theme.fontFamily
        font.pixelSize: root.size
        font.weight: Font.Bold
        color: Qt.rgba(1, 1, 1, 0.55)
    }

    ListView {
        id: lines

        anchors.fill: parent
        anchors.leftMargin: root.padding
        anchors.rightMargin: root.padding
        anchors.topMargin: 8
        anchors.bottomMargin: 8
        visible: LyricsService.available && !LyricsService.instrumental
        model: LyricsService.lines
        spacing: Math.round(root.size / 2)
        interactive: false
        currentIndex: LyricsService.synced ? LyricsService.current : -1
        highlightRangeMode: LyricsService.synced ? ListView.StrictlyEnforceRange : ListView.NoHighlightRange
        preferredHighlightBegin: height / 2 - root.size
        preferredHighlightEnd: height / 2 + root.size
        highlightMoveDuration: Theme.durationMorph
        header: Item { width: 1; height: LyricsService.synced ? lines.height / 2 : root.padding }
        footer: Item { width: 1; height: lines.height / 2 }

        layer.enabled: true
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: fade
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1
        }

        delegate: Column {
            id: verse

            required property var modelData
            required property int index

            readonly property int away: LyricsService.current < 0
                ? (LyricsService.synced ? verse.index + 1 : 1)
                : Math.abs(verse.index - LyricsService.current)
            readonly property string lineText: verse.modelData.text !== "" ? verse.modelData.text : "♪"
            readonly property string translated: verse.away === 0 ? translator.lineAt(verse.index) : ""
            readonly property bool showTranslation: verse.translated !== ""
                && verse.translated.toLowerCase() !== verse.lineText.toLowerCase()

            width: lines.width
            spacing: 2

            Text {
                width: verse.width
                text: verse.lineText
                wrapMode: Text.Wrap
                font.family: Theme.fontFamily
                font.pixelSize: root.size
                font.weight: Font.Bold
                color: verse.away === 0 && (MediaThemeService.hasSpecialTheme || MediaThemeService.hasPalette)
                    ? MediaThemeService.accentColor : "#ffffff"
                opacity: verse.away === 0 ? 1 : Math.max(0.2, 0.45 - 0.1 * (verse.away - 1))

                Behavior on color {
                    ColorAnimation { duration: 320; easing.type: Theme.easing }
                }
                Behavior on opacity {
                    NumberAnimation { duration: Theme.durationMorph; easing.type: Theme.easing }
                }
            }

            Text {
                width: verse.width
                visible: verse.showTranslation
                text: verse.translated
                wrapMode: Text.Wrap
                font.family: Theme.fontFamily
                font.pixelSize: Math.max(11, root.size - 5)
                font.weight: Font.Medium
                font.italic: true
                color: (MediaThemeService.hasSpecialTheme || MediaThemeService.hasPalette)
                    ? MediaThemeService.secondaryColor : Qt.rgba(1, 1, 1, 0.80)

                Behavior on color {
                    ColorAnimation { duration: 320; easing.type: Theme.easing }
                }
            }
        }
    }

    Rectangle {
        id: fade

        anchors.fill: lines
        visible: false
        layer.enabled: true
        gradient: Gradient {
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 0.2; color: "white" }
            GradientStop { position: 0.8; color: "white" }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }

    Rectangle {
        id: esToggle
        z: 12
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 10
        anchors.rightMargin: 12
        width: esLabel.implicitWidth + 14
        height: 20
        radius: 10
        visible: !DesktopService.editing && LyricsService.available && !LyricsService.instrumental
        opacity: cardHover.hovered ? 0.95 : (translator.enabled ? 0.50 : 0.28)
        color: translator.enabled
            ? Qt.rgba(MediaThemeService.accentColor.r, MediaThemeService.accentColor.g, MediaThemeService.accentColor.b, 0.28)
            : Qt.rgba(1, 1, 1, 0.08)
        border.width: 1
        border.color: translator.enabled
            ? Qt.rgba(MediaThemeService.accentColor.r, MediaThemeService.accentColor.g, MediaThemeService.accentColor.b, 0.72)
            : Qt.rgba(1, 1, 1, 0.22)

        Behavior on opacity { NumberAnimation { duration: 180 } }

        Text {
            id: esLabel
            anchors.centerIn: parent
            text: translator.loading ? "..." : "ES"
            color: translator.enabled ? "#ffffff" : Qt.rgba(1, 1, 1, 0.65)
            font.family: Theme.fontFamily
            font.pixelSize: 9
            font.weight: Font.Bold
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: translator.toggle()
        }
    }

    SpinningMediaBorder {
        anchors.fill: parent
        z: 10
        cornerRadius: Theme.desktopRadius
        borderWidth: 3
    }
}
