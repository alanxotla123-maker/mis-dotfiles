import QtQuick
import Quickshell.Widgets

Item {
    id: root

    property string artUrl: ""
    property string fallbackArtUrl: ""
    property string badgeUrl: ""
    property bool spinning: false
    property real labelRatio: 0.56
    property real housingRadius: 12
    property bool showHousing: false
    property color accentColor: "#ffffff"

    readonly property bool hasArt: (artSpin.aOnTop && imgA.status === Image.Ready)
        || (!artSpin.aOnTop && imgB.status === Image.Ready)
    readonly property real discSize: Math.max(0, Math.min(width, height) - (root.showHousing ? 10 : 2))

    // Pure SceneGraph vinyl housing + disc: zero Canvas repaints or offscreen FBOs during morph.
    Rectangle {
        id: housing
        anchors.fill: parent
        radius: root.housingRadius
        color: root.showHousing ? Qt.rgba(0, 0, 0, 0.28) : "transparent"
        border.color: root.showHousing
            ? Qt.rgba(root.accentColor.r, root.accentColor.g, root.accentColor.b, 0.34)
            : "transparent"
        border.width: root.showHousing ? 1 : 0
        clip: true

        Rectangle {
            id: disc
            anchors.centerIn: parent
            width: root.discSize
            height: root.discSize
            radius: width / 2
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.20)
            gradient: Gradient {
                orientation: Gradient.Vertical
                GradientStop { position: 0.0; color: "#232832" }
                GradientStop { position: 0.5; color: "#11141a" }
                GradientStop { position: 1.0; color: "#090b0f" }
            }

            // Concentric vinyl grooves using lightweight GPU rectangles.
            Repeater {
                model: [0.88, 0.78, 0.68]
                Rectangle {
                    required property real modelData
                    anchors.centerIn: parent
                    width: disc.width * modelData
                    height: width
                    radius: width / 2
                    color: "transparent"
                    border.width: 1
                    border.color: Qt.rgba(1, 1, 1, 0.06)
                }
            }

            Item {
                id: artSpin
                anchors.centerIn: parent
                width: disc.width * root.labelRatio
                height: width

                property bool aOnTop: true

                function pushArt(): void {
                    const nxt = aOnTop ? imgB : imgA
                    nxt.useFallbackArt = false
                    nxt.source = root.artUrl
                    if (root.artUrl === "")
                        aOnTop = !aOnTop
                }

                Connections {
                    target: root
                    function onArtUrlChanged(): void { artSpin.pushArt() }
                }

                Component.onCompleted: imgA.source = root.artUrl

                ClippingRectangle {
                    anchors.fill: parent
                    radius: width / 2
                    color: root.hasArt ? "transparent" : "#181d26"
                    border.width: 1
                    border.color: Qt.rgba(1, 1, 1, 0.32)
                    contentUnderBorder: true

                    Image {
                        id: imgA
                        anchors.fill: parent
                        property bool useFallbackArt: false
                        asynchronous: true
                        cache: true
                        fillMode: Image.PreserveAspectCrop
                        mipmap: true
                        smooth: true
                        sourceSize.width: 240
                        sourceSize.height: 240
                        opacity: (artSpin.aOnTop && status === Image.Ready) ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: 280; easing.type: Easing.InOutQuad } }
                        onStatusChanged: {
                            if (status === Image.Error && !useFallbackArt && root.fallbackArtUrl !== "") {
                                useFallbackArt = true
                                source = root.fallbackArtUrl
                            } else if (status === Image.Ready && !artSpin.aOnTop) {
                                artSpin.aOnTop = true
                            }
                        }
                    }

                    Image {
                        id: imgB
                        anchors.fill: parent
                        property bool useFallbackArt: false
                        asynchronous: true
                        cache: true
                        fillMode: Image.PreserveAspectCrop
                        mipmap: true
                        smooth: true
                        sourceSize.width: 240
                        sourceSize.height: 240
                        opacity: (!artSpin.aOnTop && status === Image.Ready) ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: 280; easing.type: Easing.InOutQuad } }
                        onStatusChanged: {
                            if (status === Image.Error && !useFallbackArt && root.fallbackArtUrl !== "") {
                                useFallbackArt = true
                                source = root.fallbackArtUrl
                            } else if (status === Image.Ready && artSpin.aOnTop) {
                                artSpin.aOnTop = false
                            }
                        }
                    }
                }

                NumberAnimation on rotation {
                    running: root.spinning && root.visible
                    loops: Animation.Infinite
                    from: 0
                    to: 360
                    duration: 3800
                }
            }

            // Metallic center spindle hole
            Rectangle {
                anchors.centerIn: parent
                width: Math.max(5, Math.min(10, disc.width * 0.095))
                height: width
                radius: width / 2
                color: "#cbd5e1"

                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width * 0.62
                    height: width
                    radius: width / 2
                    color: "#090d14"
                }
            }
        }
        Rectangle {
            id: badge
            visible: root.badgeUrl !== "" && badgeImg.status === Image.Ready
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: root.showHousing ? 4 : 0
            width: Math.max(16, Math.min(34, Math.round(root.width * 0.30)))
            height: width
            radius: width / 2
            color: Qt.rgba(0, 0, 0, 0.72)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.25)

            Image {
                id: badgeImg
                anchors.fill: parent
                anchors.margins: 1
                source: root.badgeUrl
                fillMode: Image.PreserveAspectFit
                smooth: true
                mipmap: true
                sourceSize.width: 68
                sourceSize.height: 68
            }
        }
    }
}
