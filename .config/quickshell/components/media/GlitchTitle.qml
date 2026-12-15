import QtQuick

import "../../theme"

Item {
    id: root

    property string text: ""
    property color color: Theme.text
    property string fontFamily: Theme.fontFamily
    property int pixelSize: Theme.fontSizeMedium
    property int fontWeight: Font.DemiBold
    property int horizontalAlignment: Text.AlignLeft
    property int maximumLineCount: 1
    property int wrapMode: Text.NoWrap

    property bool glitchEnabled: false
    property bool glitchActive: false
    property real glitchX: 0
    property color glitchColorA: "#00e5ff"
    property color glitchColorB: "#ff2d8f"

    implicitWidth: mainLabel.implicitWidth
    implicitHeight: mainLabel.implicitHeight

    Text {
        width: parent.width
        x: root.glitchActive ? root.glitchX : 0
        text: root.text
        color: root.glitchColorA
        opacity: (root.glitchEnabled && root.glitchActive) ? 0.85 : 0
        font.family: root.fontFamily
        font.pixelSize: root.pixelSize
        font.weight: root.fontWeight
        horizontalAlignment: root.horizontalAlignment
        maximumLineCount: root.maximumLineCount
        wrapMode: root.wrapMode
        elide: Text.ElideRight
    }

    Text {
        width: parent.width
        x: root.glitchActive ? -root.glitchX : 0
        text: root.text
        color: root.glitchColorB
        opacity: (root.glitchEnabled && root.glitchActive) ? 0.85 : 0
        font.family: root.fontFamily
        font.pixelSize: root.pixelSize
        font.weight: root.fontWeight
        horizontalAlignment: root.horizontalAlignment
        maximumLineCount: root.maximumLineCount
        wrapMode: root.wrapMode
        elide: Text.ElideRight
    }

    Text {
        id: mainLabel
        width: parent.width
        text: root.text
        color: root.color
        font.family: root.fontFamily
        font.pixelSize: root.pixelSize
        font.weight: root.fontWeight
        horizontalAlignment: root.horizontalAlignment
        maximumLineCount: root.maximumLineCount
        wrapMode: root.wrapMode
        elide: Text.ElideRight
    }
}
