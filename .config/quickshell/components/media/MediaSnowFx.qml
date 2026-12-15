import QtQuick
import Qt5Compat.GraphicalEffects

Item {
    id: snowRoot

    property bool active: false
    property bool warmGold: false
    property real cornerRadius: 16
    property int flakeCount: 36

    opacity: snowRoot.active ? 1.0 : 0.0
    visible: opacity > 0.001
    Behavior on opacity { NumberAnimation { duration: 480; easing.type: Easing.InOutQuad } }

    layer.enabled: snowRoot.cornerRadius > 0
    layer.effect: OpacityMask {
        maskSource: Item {
            width: snowRoot.width
            height: snowRoot.height
            Rectangle { anchors.fill: parent; radius: snowRoot.cornerRadius }
        }
    }

    Canvas {
        id: snowCanvas
        anchors.fill: parent
        property var flakes: []

        function initFlakes() {
            if (width <= 0 || height <= 0)
                return
            const arr = []
            for (let i = 0; i < snowRoot.flakeCount; i++) {
                arr.push({
                    x: Math.random() * width,
                    y: Math.random() * height,
                    r: 0.9 + Math.random() * 1.9,
                    vy: 0.35 + Math.random() * 0.75,
                    vx: (Math.random() - 0.5) * 0.35,
                    alpha: 0.25 + Math.random() * 0.45,
                    phase: Math.random() * Math.PI * 2
                })
            }
            flakes = arr
        }

        onWidthChanged: if (flakes.length === 0 && width > 0) initFlakes()
        onHeightChanged: if (flakes.length === 0 && height > 0) initFlakes()

        onPaint: {
            const ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            if (flakes.length === 0)
                return
            const rgb = snowRoot.warmGold ? "255, 244, 214" : "235, 245, 255"
            for (let i = 0; i < flakes.length; i++) {
                const f = flakes[i]
                const a = snowRoot.warmGold ? Math.min(0.85, f.alpha * 1.35) : f.alpha
                ctx.fillStyle = "rgba(" + rgb + ", " + a.toFixed(2) + ")"
                ctx.beginPath()
                ctx.arc(f.x, f.y, f.r, 0, Math.PI * 2)
                ctx.fill()
            }
        }
    }

    Timer {
        interval: 45
        running: snowRoot.active && snowRoot.visible
        repeat: true
        onTriggered: {
            if (snowCanvas.flakes.length === 0)
                snowCanvas.initFlakes()
            const list = snowCanvas.flakes
            for (let i = 0; i < list.length; i++) {
                const f = list[i]
                f.phase += 0.05
                f.y += f.vy
                f.x += f.vx + Math.sin(f.phase) * 0.22
                if (f.y > snowCanvas.height + 4) {
                    f.y = -4
                    f.x = Math.random() * snowCanvas.width
                }
                if (f.x < -4) f.x = snowCanvas.width + 4
                if (f.x > snowCanvas.width + 4) f.x = -4
            }
            snowCanvas.requestPaint()
        }
    }
}
