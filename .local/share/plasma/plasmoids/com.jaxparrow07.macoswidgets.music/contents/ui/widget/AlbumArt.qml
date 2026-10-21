import QtQuick
import QtQuick.Effects
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as Plasma5Support

Item {
    id: art

    property string artUrl: ""
    property real radius: 12
    property color fallbackColor: "#2c2c2e"
    property color fallbackIconColor: "#ffffff"

    scale: clickArea.containsMouse ? 1.05 : 1.0
    Behavior on scale {
        NumberAnimation { duration: 150; easing.type: Easing.OutQuad }
    }

    Plasma5Support.DataSource {
        id: execSource
        engine: "executable"
        connectedSources: []
        onNewData: function(sourceName, data) {
            disconnectSource(sourceName)
        }
    }

    Image {
        id: coverImage
        anchors.fill: parent
        source: art.artUrl
        fillMode: Image.PreserveAspectCrop
        smooth: true
        mipmap: true
        visible: false
        layer.enabled: true
        cache: false
    }

    Item {
        id: roundMask
        anchors.fill: parent
        layer.enabled: true
        visible: false

        Rectangle {
            anchors.fill: parent
            radius: art.radius
            color: "white"
        }
    }

    Rectangle {
        anchors.fill: parent
        color: art.fallbackColor
        radius: art.radius
        opacity: 0.3
    }

    MultiEffect {
        anchors.fill: parent
        source: coverImage
        maskEnabled: true
        maskSource: roundMask
        visible: art.artUrl !== ""
    }

    Kirigami.Icon {
        anchors.centerIn: parent
        width: parent.width * 0.35
        height: parent.height * 0.35
        source: "media-optical-audio"
        color: art.fallbackIconColor
        opacity: 0.4
        visible: art.artUrl === ""
    }

    // Hover glow indicator
    Rectangle {
        anchors.fill: parent
        radius: art.radius
        color: "transparent"
        border.color: clickArea.containsMouse ? Qt.rgba(1, 1, 1, 0.4) : "transparent"
        border.width: 1.5
        Behavior on border.color {
            ColorAnimation { duration: 150 }
        }
    }

    MouseArea {
        id: clickArea
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        hoverEnabled: true
        onClicked: {
            var script = "/home/alanxotla/.local/bin/toggle_music_wallpaper.sh"
            execSource.disconnectSource(script)
            var runCmd = script + " " + Date.now()
            execSource.connectSource(runCmd)
        }
    }
}
