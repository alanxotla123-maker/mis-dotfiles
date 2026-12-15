import QtQuick
import Qt5Compat.GraphicalEffects

Item {
    id: root

    property string artUrl: ""
    property string fallbackArtUrl: ""
    property bool spinning: false
    property real labelRatio: 0.56
    property real housingRadius: 12
    property bool showHousing: false
    property color accentColor: "#ffffff"

    readonly property bool hasArt: (artSpin.aOnTop && imgA.status === Image.Ready)
        || (!artSpin.aOnTop && imgB.status === Image.Ready)

    RectangularGlow {
        anchors.fill: housing
        visible: root.showHousing && root.hasArt
        glowRadius: root.spinning ? 14 : 6
        spread: 0.08
        color: Qt.rgba(root.accentColor.r, root.accentColor.g, root.accentColor.b, root.spinning ? 0.38 : 0.16)
        cornerRadius: root.housingRadius

        Behavior on glowRadius { NumberAnimation { duration: 480; easing.type: Easing.InOutQuad } }
        Behavior on color { ColorAnimation { duration: 420 } }
    }

    Rectangle {
        id: housing
        anchors.fill: parent
        radius: root.housingRadius
        color: root.showHousing ? Qt.rgba(0, 0, 0, 0.25) : "transparent"
        border.color: root.showHousing
            ? Qt.rgba(root.accentColor.r, root.accentColor.g, root.accentColor.b, 0.38)
            : "transparent"
        border.width: root.showHousing ? 1 : 0
        clip: true

        Canvas {
            id: vinylCanvas
            anchors.fill: parent
            antialiasing: true
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()

            onPaint: {
                const ctx = getContext("2d")
                const w = width
                const h = height
                ctx.clearRect(0, 0, w, h)
                const cx = w / 2
                const cy = h / 2
                const pad = Math.max(1, Math.min(w, h) * 0.04)
                const r = Math.min(w, h) / 2 - pad
                if (r <= 8)
                    return

                const bg = ctx.createRadialGradient(cx - r * 0.25, cy - r * 0.25, r * 0.1, cx, cy, r)
                bg.addColorStop(0.0, "#242933")
                bg.addColorStop(0.55, "#11141a")
                bg.addColorStop(0.96, "#080a0e")
                bg.addColorStop(1.0, "#2b323f")
                ctx.fillStyle = bg
                ctx.beginPath()
                ctx.arc(cx, cy, r, 0, Math.PI * 2)
                ctx.fill()

                ctx.save()
                ctx.beginPath()
                ctx.arc(cx, cy, r - 1, 0, Math.PI * 2)
                ctx.clip()

                for (let k = 0; k < 2; k++) {
                    const baseAngle = k === 0 ? -Math.PI * 0.72 : Math.PI * 0.28
                    const sheen = ctx.createLinearGradient(
                        cx + Math.cos(baseAngle) * r,
                        cy + Math.sin(baseAngle) * r,
                        cx, cy
                    )
                    sheen.addColorStop(0.0, "rgba(255, 255, 255, 0.16)")
                    sheen.addColorStop(0.6, "rgba(190, 220, 255, 0.05)")
                    sheen.addColorStop(1.0, "rgba(255, 255, 255, 0.0)")
                    ctx.fillStyle = sheen
                    ctx.beginPath()
                    ctx.moveTo(cx, cy)
                    ctx.arc(cx, cy, r, baseAngle - 0.34, baseAngle + 0.34)
                    ctx.closePath()
                    ctx.fill()
                }
                ctx.restore()

                const innerR = r * root.labelRatio
                const grooveStep = Math.max(2.2, r * 0.045)
                for (let gr = innerR + grooveStep; gr < r - 1.5; gr += grooveStep) {
                    ctx.beginPath()
                    ctx.arc(cx, cy, gr, 0, Math.PI * 2)
                    ctx.strokeStyle = ((Math.round(gr) % 2) === 0)
                        ? "rgba(255, 255, 255, 0.065)"
                        : "rgba(0, 0, 0, 0.40)"
                    ctx.lineWidth = 0.8
                    ctx.stroke()
                }

                ctx.beginPath()
                ctx.arc(cx, cy, r - 0.5, 0, Math.PI * 2)
                ctx.strokeStyle = "rgba(255, 255, 255, 0.20)"
                ctx.lineWidth = 1
                ctx.stroke()
            }
        }

        Item {
            id: artSpin
            anchors.fill: parent

            readonly property real pad: Math.max(1, Math.min(width, height) * 0.04)
            readonly property real labelD: Math.max(0, (Math.min(width, height) / 2 - pad) * root.labelRatio * 2)
            property bool aOnTop: true

            function pushArt() {
                const nxt = aOnTop ? imgB : imgA
                nxt.useFallbackArt = false
                nxt.source = root.artUrl
                if (root.artUrl === "")
                    aOnTop = !aOnTop
            }

            Connections {
                target: root
                function onArtUrlChanged() { artSpin.pushArt() }
            }

            Component.onCompleted: imgA.source = root.artUrl

            Image {
                id: imgA
                anchors.centerIn: parent
                width: artSpin.labelD
                height: artSpin.labelD
                property bool useFallbackArt: false
                asynchronous: true
                cache: true
                fillMode: Image.PreserveAspectCrop
                mipmap: true
                smooth: true
                sourceSize.width: 320
                sourceSize.height: 320
                layer.enabled: width > 0
                layer.effect: OpacityMask {
                    maskSource: Rectangle {
                        width: imgA.width
                        height: imgA.height
                        radius: imgA.width / 2
                    }
                }
                opacity: (artSpin.aOnTop && status === Image.Ready) ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 340; easing.type: Easing.InOutQuad } }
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
                anchors.centerIn: parent
                width: artSpin.labelD
                height: artSpin.labelD
                property bool useFallbackArt: false
                asynchronous: true
                cache: true
                fillMode: Image.PreserveAspectCrop
                mipmap: true
                smooth: true
                sourceSize.width: 320
                sourceSize.height: 320
                layer.enabled: width > 0
                layer.effect: OpacityMask {
                    maskSource: Rectangle {
                        width: imgB.width
                        height: imgB.height
                        radius: imgB.width / 2
                    }
                }
                opacity: (!artSpin.aOnTop && status === Image.Ready) ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 340; easing.type: Easing.InOutQuad } }
                onStatusChanged: {
                    if (status === Image.Error && !useFallbackArt && root.fallbackArtUrl !== "") {
                        useFallbackArt = true
                        source = root.fallbackArtUrl
                    } else if (status === Image.Ready && artSpin.aOnTop) {
                        artSpin.aOnTop = false
                    }
                }
            }

            NumberAnimation on rotation {
                running: root.spinning && root.visible
                loops: Animation.Infinite
                from: 0
                to: 360
                duration: 3600
            }
        }

        Canvas {
            id: labelCanvas
            anchors.fill: parent
            antialiasing: true
            property bool artShown: root.hasArt
            onArtShownChanged: requestPaint()
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()

            onPaint: {
                const ctx = getContext("2d")
                const w = width
                const h = height
                ctx.clearRect(0, 0, w, h)
                const cx = w / 2
                const cy = h / 2
                const pad = Math.max(1, Math.min(w, h) * 0.04)
                const r = Math.min(w, h) / 2 - pad
                if (r <= 8)
                    return
                const lr = r * root.labelRatio

                if (!root.hasArt) {
                    const lbl = ctx.createLinearGradient(cx, cy - lr, cx, cy + lr)
                    lbl.addColorStop(0.0, "#334155")
                    lbl.addColorStop(0.48, "#111827")
                    lbl.addColorStop(1.0, "#05070a")
                    ctx.fillStyle = lbl
                    ctx.beginPath()
                    ctx.arc(cx, cy, lr, 0, Math.PI * 2)
                    ctx.fill()
                }

                ctx.beginPath()
                ctx.arc(cx, cy, lr, 0, Math.PI * 2)
                ctx.strokeStyle = "rgba(255, 255, 255, 0.35)"
                ctx.lineWidth = 1
                ctx.stroke()

                const holeOuter = Math.max(2.5, Math.min(5.0, r * 0.095))
                const holeInner = Math.max(1.5, holeOuter * 0.65)
                ctx.fillStyle = "#cbd5e1"
                ctx.beginPath()
                ctx.arc(cx, cy, holeOuter, 0, Math.PI * 2)
                ctx.fill()
                ctx.fillStyle = "#090d14"
                ctx.beginPath()
                ctx.arc(cx, cy, holeInner, 0, Math.PI * 2)
                ctx.fill()
            }
        }
    }
}
