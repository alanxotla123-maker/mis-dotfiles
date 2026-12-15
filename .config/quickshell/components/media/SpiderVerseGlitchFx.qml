import QtQuick
import Qt5Compat.GraphicalEffects

Item {
    id: fx

    property bool active: false
    property bool isLive: true
    property string posterSource: ""
    property var palette: []
    property var burstPalette: []
    property bool ambientEnabled: true
    property bool burstEnabled: true
    property bool slicesEnabled: true
    property bool frameEnabled: true
    property bool glowsEnabled: true
    property real washOpacity: 0.14
    property bool speedLinesEnabled: false
    property bool halftoneEnabled: true
    property real halftoneOpacity: 0.30
    property real cornerRadius: 16
    property bool flatTop: false
    property real glitchChance: 0.30
    property real sliceOpacity: 0.62
    property real tintOpacity: 0.0
    property string backdropSource: ""
    property real backdropOpacity: 0.45
    property real backdropCenterY: 0.5
    property int burstSteps: 3
    property real burstIntensity: 1.0

    property bool glitchActive: false
    property bool altGlitchPalette: false
    property int burstKind: 0
    property bool flashFrame: false
    property var bandRects: [
        { y: 0, h: 10, dx: 0 },
        { y: 10, h: 10, dx: 0 },
        { y: 20, h: 10, dx: 0 },
        { y: 30, h: 10, dx: 0 }
    ]
    property real glitchX: 0
    property real glitchY: 0
    property int glitchStep: 0

    readonly property bool hasCustomPalette: palette.length >= 2

    function clampLum(c, maxL) {
        const l = 0.299 * c.r + 0.587 * c.g + 0.114 * c.b
        if (l <= maxL || l <= 0.001)
            return c
        const f = maxL / l
        return Qt.rgba(Math.min(1, c.r * f), Math.min(1, c.g * f), Math.min(1, c.b * f), 1)
    }

    readonly property color ambientA: hasCustomPalette ? fx.clampLum(palette[0], 0.52) : "#00e5ff"
    readonly property color ambientB: hasCustomPalette ? fx.clampLum(palette[1], 0.46) : "#ff2d55"
    readonly property color ambientC: hasCustomPalette && palette.length >= 3 ? fx.clampLum(palette[2], 0.42) : "#a855f7"

    readonly property color glitchColorA: burstPalette.length >= 1 ? burstPalette[0] : (altGlitchPalette ? "#facc15" : "#00e5ff")
    readonly property color glitchColorB: burstPalette.length >= 2 ? burstPalette[1] : (altGlitchPalette ? "#a855f7" : "#ff2d8f")
    readonly property color glitchColorC: burstPalette.length >= 3 ? burstPalette[2] : (altGlitchPalette ? "#fde047" : "#facc15")

    opacity: fx.active ? 1.0 : 0.0
    visible: opacity > 0.001
    clip: fx.cornerRadius <= 0
    Behavior on opacity { NumberAnimation { duration: 360; easing.type: Easing.InOutQuad } }

    layer.enabled: fx.cornerRadius > 0
    layer.effect: OpacityMask {
        maskSource: Item {
            width: fx.width
            height: fx.height
            Rectangle {
                anchors.fill: parent
                radius: fx.cornerRadius
                topLeftRadius: fx.flatTop ? 0 : fx.cornerRadius
                topRightRadius: fx.flatTop ? 0 : fx.cornerRadius
            }
        }
    }

    function cssColor(c) {
        return "#" + ("0" + Math.round(c.r * 255).toString(16)).slice(-2)
            + ("0" + Math.round(c.g * 255).toString(16)).slice(-2)
            + ("0" + Math.round(c.b * 255).toString(16)).slice(-2)
    }

    function rgbStr(c, a) {
        return "rgba(" + Math.round(c.r * 255) + ", " + Math.round(c.g * 255) + ", " + Math.round(c.b * 255) + ", " + a + ")"
    }

    function randomizeSliceOffsets() {
        fx.glitchX = (Math.random() > 0.5 ? 1 : -1) * (3.5 + Math.random() * 4.5)
        fx.glitchY = (Math.random() - 0.5) * 2.5
        fx.flashFrame = Math.random() < 0.16

        const bands = []
        let by = 0
        const nb = 4
        for (let i = 0; i < nb; i++) {
            const bh = (i === nb - 1)
                ? Math.max(1, fx.height - by)
                : Math.max(1, fx.height * (0.14 + Math.random() * 0.22))
            const dx = Math.random() < 0.25 ? 0 : (Math.random() > 0.5 ? 1 : -1) * (6 + Math.random() * 26)
            bands.push({ y: by, h: bh, dx: dx })
            by += bh
        }
        fx.bandRects = bands
    }

    Timer {
        interval: 380
        running: fx.active && fx.isLive && fx.visible && fx.burstEnabled
        repeat: true
        onTriggered: {
            if (!fx.glitchActive && Math.random() > (1.0 - fx.glitchChance)) {
                fx.glitchStep = fx.burstSteps + Math.floor(Math.random() * 2)
                fx.altGlitchPalette = Math.random() > 0.55
                fx.burstKind = Math.floor(Math.random() * 4)
                fx.glitchActive = true
                fx.randomizeSliceOffsets()
                spiderGlitchCanvas.requestPaint()
                glitchFrameTimer.restart()
            }
        }
    }

    Timer {
        id: glitchFrameTimer
        interval: 75
        repeat: false
        onTriggered: {
            fx.glitchStep--
            if (fx.glitchStep > 0) {
                if (fx.glitchStep % 2 === 0) {
                    fx.glitchActive = false
                    fx.glitchX = 0
                    fx.glitchY = 0
                } else {
                    fx.glitchActive = true
                    fx.randomizeSliceOffsets()
                    spiderGlitchCanvas.requestPaint()
                }
                glitchFrameTimer.restart()
            } else {
                fx.glitchActive = false
                fx.glitchX = 0
                fx.glitchY = 0
            }
        }
    }

    Image {
        anchors.fill: parent
        visible: fx.ambientEnabled && fx.backdropSource !== ""
        source: fx.backdropSource
        sourceSize.width: 480
        sourceSize.height: 270
        fillMode: Image.PreserveAspectCrop
        horizontalAlignment: Image.AlignHCenter
        verticalAlignment: Image.AlignVCenter
        asynchronous: true
        cache: true
        opacity: fx.backdropOpacity
    }

    Rectangle {
        visible: fx.ambientEnabled && fx.tintOpacity > 0.001
        anchors.fill: parent
        color: "#090812"
        opacity: fx.tintOpacity
    }

    Rectangle {
        anchors.fill: parent
        visible: fx.ambientEnabled && fx.washOpacity > 0.001
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: Qt.rgba(fx.ambientB.r, fx.ambientB.g, fx.ambientB.b, fx.washOpacity) }
            GradientStop { position: 0.5; color: Qt.rgba(fx.ambientC.r, fx.ambientC.g, fx.ambientC.b, fx.washOpacity * 0.45) }
            GradientStop { position: 1.0; color: Qt.rgba(fx.ambientA.r, fx.ambientA.g, fx.ambientA.b, fx.washOpacity) }
        }
    }

    Item {
        anchors.fill: parent
        visible: fx.ambientEnabled && fx.glowsEnabled

        RadialGradient {
            anchors.fill: parent
            horizontalOffset: -width * 0.46
            verticalOffset: -height * 0.34
            horizontalRadius: width * 1.05
            verticalRadius: height * 1.15
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(fx.ambientB.r, fx.ambientB.g, fx.ambientB.b, 0.24) }
                GradientStop { position: 0.55; color: Qt.rgba(fx.ambientB.r, fx.ambientB.g, fx.ambientB.b, 0.10) }
                GradientStop { position: 1.0; color: "transparent" }
            }
        }

        RadialGradient {
            anchors.fill: parent
            horizontalOffset: width * 0.46
            verticalOffset: height * 0.34
            horizontalRadius: width * 1.05
            verticalRadius: height * 1.15
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(fx.ambientA.r, fx.ambientA.g, fx.ambientA.b, 0.22) }
                GradientStop { position: 0.55; color: Qt.rgba(fx.ambientA.r, fx.ambientA.g, fx.ambientA.b, 0.09) }
                GradientStop { position: 1.0; color: "transparent" }
            }
        }
    }

    // Fixed pre-allocated slice pool: avoids creating/destroying Image items per burst tick.
    Item {
        anchors.fill: parent
        visible: fx.burstEnabled && fx.slicesEnabled && fx.glitchActive && fx.posterSource !== ""
        clip: true

        Repeater {
            model: 4
            delegate: Item {
                required property int index
                readonly property var band: (index < fx.bandRects.length) ? fx.bandRects[index] : ({ y: 0, h: 1, dx: 0 })
                x: 0
                y: band.y
                width: fx.width
                height: Math.max(1, band.h)
                clip: true

                Image {
                    x: band.dx
                    y: -band.y
                    width: fx.width
                    height: fx.height
                    source: fx.posterSource
                    sourceSize.width: 360
                    sourceSize.height: 200
                    fillMode: Image.PreserveAspectCrop
                    verticalAlignment: Image.AlignVCenter
                    asynchronous: true
                    cache: true
                    opacity: fx.sliceOpacity
                }

                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 1.5
                    visible: band.dx !== 0
                    color: index % 2 === 0 ? fx.glitchColorA : fx.glitchColorB
                    opacity: 0.65
                }
            }
        }
    }

    // Lightweight chromatic edge wash during bursts (replaces heavy per-frame ColorOverlay FBOs).
    Rectangle {
        anchors.fill: parent
        visible: fx.burstEnabled && fx.glitchActive
        opacity: 0.16
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: fx.glitchColorA }
            GradientStop { position: 0.5; color: "transparent" }
            GradientStop { position: 1.0; color: fx.glitchColorB }
        }
    }

    Canvas {
        id: halftoneCanvas
        anchors.fill: parent
        visible: fx.ambientEnabled && fx.halftoneEnabled
        opacity: fx.halftoneOpacity
        renderStrategy: Canvas.Cooperative
        Component.onCompleted: requestPaint()
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onVisibleChanged: if (visible) requestPaint()

        Connections {
            target: fx
            function onAmbientAChanged() { halftoneCanvas.requestPaint() }
            function onAmbientBChanged() { halftoneCanvas.requestPaint() }
            function onAmbientCChanged() { halftoneCanvas.requestPaint() }
        }

        onPaint: {
            const ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            if (width <= 0 || height <= 0)
                return

            const step = 10
            for (let row = 0, y = 2; y <= height + 4; y += step, row++) {
                const xOff = (row % 2 === 0) ? 2 : 7
                for (let x = xOff; x <= width + 4; x += step) {
                    const u = x / width
                    const d = (u < 0.35 || u > 0.65) ? 2.4 : 1.6
                    if (u < 0.38)
                        ctx.fillStyle = fx.rgbStr(fx.ambientB, 0.38)
                    else if (u > 0.62)
                        ctx.fillStyle = fx.rgbStr(fx.ambientA, 0.38)
                    else
                        ctx.fillStyle = fx.rgbStr(fx.ambientC, 0.22)
                    ctx.fillRect(x, y, d, d)
                }
            }
        }
    }

    Rectangle {
        visible: fx.ambientEnabled && fx.frameEnabled
        anchors.fill: parent
        anchors.margins: 4
        radius: Math.max(4, fx.cornerRadius - 4)
        color: "transparent"
        border.width: 1
        border.color: Qt.rgba(255, 255, 255, 0.20)
    }

    Rectangle {
        visible: fx.ambientEnabled && fx.frameEnabled
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 16
        anchors.rightMargin: 16
        height: 2
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 0.3; color: fx.ambientB }
            GradientStop { position: 0.7; color: fx.ambientA }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }

    Canvas {
        id: spiderGlitchCanvas
        anchors.fill: parent
        visible: fx.burstEnabled && fx.glitchActive
        renderStrategy: Canvas.Cooperative

        onPaint: {
            const ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            if (!fx.glitchActive || width <= 0 || height <= 0)
                return

            const pal = fx.altGlitchPalette
                ? [fx.cssColor(fx.glitchColorC), fx.cssColor(fx.glitchColorB), fx.cssColor(fx.glitchColorA), "#ffffff"]
                : [fx.cssColor(fx.glitchColorA), fx.cssColor(fx.glitchColorB), fx.cssColor(fx.glitchColorC), "#ffffff"]

            // Fast Ben-Day dot patch using fillRect (avoids costly per-dot arc paths).
            const pw = 54 + Math.random() * Math.min(110, width * 0.40)
            const ph = 18 + Math.random() * Math.min(54, height * 0.45)
            const px = Math.random() * Math.max(1, width - pw)
            const py = Math.random() * Math.max(1, height - ph)
            const step = 8
            ctx.fillStyle = pal[Math.floor(Math.random() * 3)]
            ctx.globalAlpha = 0.78
            for (let row = 0, dy = py; dy < py + ph; dy += step, row++) {
                const xOff = (row % 2 === 0) ? 0 : 4
                for (let dx2 = px + xOff; dx2 < px + pw; dx2 += step)
                    ctx.fillRect(dx2, dy, 3, 3)
            }

            const lines = Math.round((3 + Math.floor(Math.random() * 3)) * fx.burstIntensity)
            for (let i = 0; i < lines; i++) {
                const ly = 6 + Math.random() * Math.max(1, height - 12)
                const lx = Math.random() * (width * 0.35)
                const lw = width * (0.25 + Math.random() * 0.65)
                ctx.globalAlpha = 0.85
                ctx.fillStyle = pal[Math.floor(Math.random() * pal.length)]
                ctx.fillRect(lx, ly, lw, Math.random() < 0.25 ? 3.0 : 1.6)
            }

            if (fx.burstKind === 1 || fx.burstKind === 3) {
                const by = Math.random() * Math.max(1, height - 16)
                const bh = 6 + Math.random() * 14
                ctx.fillStyle = "rgba(0, 0, 0, 0.32)"
                ctx.fillRect(0, by, width, bh)
                ctx.fillStyle = pal[Math.floor(Math.random() * pal.length)]
                ctx.fillRect(0, by + bh, width, 1.5)
            }

            if (fx.burstKind === 2 || fx.burstKind === 3) {
                for (let c = 0; c < 2; c++) {
                    const cvx = Math.random() * width
                    const cvw = 2 + Math.random() * 4
                    const cvy = Math.random() * Math.max(1, height * 0.5)
                    const cvh = 14 + Math.random() * (height * 0.45)
                    ctx.globalAlpha = 0.78
                    ctx.fillStyle = pal[Math.floor(Math.random() * pal.length)]
                    ctx.fillRect(cvx, cvy, cvw, cvh)
                }
            }

            const shards = Math.round((4 + Math.floor(Math.random() * 4)) * fx.burstIntensity)
            for (let s = 0; s < shards; s++) {
                const sx = 10 + Math.random() * Math.max(1, width - 20)
                const sy = 6 + Math.random() * Math.max(1, height - 12)
                ctx.globalAlpha = 0.88
                ctx.fillStyle = pal[Math.floor(Math.random() * pal.length)]
                ctx.fillRect(sx, sy, 3 + Math.random() * 9, 2 + Math.random() * 3)
            }
            ctx.globalAlpha = 1.0
        }
    }

    Rectangle {
        anchors.fill: parent
        visible: fx.burstEnabled && fx.glitchActive && fx.flashFrame
        color: "#ffffff"
        opacity: 0.10
    }
}
