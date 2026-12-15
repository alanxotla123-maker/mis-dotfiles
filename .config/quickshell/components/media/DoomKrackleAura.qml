import QtQuick
import Qt5Compat.GraphicalEffects

Item {
    id: auraRoot

    property bool active: false
    property bool outerBleed: false
    property real cornerRadius: 16
    property real auraIntensity: 0.82

    opacity: auraRoot.active ? 1.0 : 0.0
    visible: opacity > 0.001
    Behavior on opacity { NumberAnimation { duration: 750; easing.type: Easing.InOutQuad } }

    layer.enabled: !auraRoot.outerBleed && auraRoot.cornerRadius > 0
    layer.effect: OpacityMask {
        maskSource: Item {
            width: auraRoot.width
            height: auraRoot.height
            Rectangle { anchors.fill: parent; radius: auraRoot.cornerRadius }
        }
    }

    QtObject {
        id: glowState
        property real alpha: 0.24
        property real rad: 18
        Behavior on alpha { NumberAnimation { duration: 220; easing.type: Easing.OutQuad } }
        Behavior on rad { NumberAnimation { duration: 260; easing.type: Easing.OutQuad } }
    }

    RectangularGlow {
        anchors.fill: parent
        visible: auraRoot.visible && auraRoot.outerBleed
        glowRadius: glowState.rad
        spread: 0.02
        color: Qt.rgba(16 / 255, 185 / 255, 129 / 255, Math.max(0.10, glowState.alpha))
        cornerRadius: auraRoot.cornerRadius
    }

    Canvas {
        id: doomCanvas
        anchors.fill: parent
        anchors.margins: auraRoot.outerBleed ? -40 : 0
        property var plumes: []
        property var specks: []
        property var motes: []
        property real ringPhase: 0.0

        function borderRay(theta, pad, cw, ch) {
            const ca = Math.cos(theta)
            const sa = Math.sin(theta)
            const hw = cw * 0.5
            const hh = ch * 0.5
            const cx = pad + hw
            const cy = pad + hh
            const tx = Math.abs(ca) > 0.0001 ? hw / Math.abs(ca) : 1e9
            const ty = Math.abs(sa) > 0.0001 ? hh / Math.abs(sa) : 1e9
            const dist = Math.min(tx, ty)
            return { x: cx + ca * dist, y: cy + sa * dist, dx: ca, dy: sa }
        }

        function spawnPlume(randomLife) {
            return {
                theta: Math.random() * Math.PI * 2,
                life: randomLife ? Math.random() : 0.0,
                speed: 0.005 + Math.random() * 0.008,
                rad: 16 + Math.random() * 16,
                maxOut: 5.0 + Math.random() * 9.0,
                tangDrift: (Math.random() - 0.5) * 10.0
            }
        }

        function spawnSpeck(randomLife) {
            const pal = ["#020604", "#020604", "#052e16", "#04120a", "#ffffff", "#a5f3fc", "#4ade80"]
            const c = pal[Math.floor(Math.random() * pal.length)]
            const dark = (c === "#020604" || c === "#052e16" || c === "#04120a")
            return {
                theta: Math.random() * Math.PI * 2,
                life: randomLife ? Math.random() : 0.0,
                speed: 0.010 + Math.random() * 0.016,
                maxOut: 6.0 + Math.pow(Math.random(), 1.15) * 16.0,
                tangDrift: (Math.random() - 0.5) * 9.0,
                r: dark ? (1.4 + Math.random() * 1.9) : (0.9 + Math.pow(Math.random(), 1.5) * 1.5),
                color: c
            }
        }

        function spawnMote() {
            const colors = ["52, 211, 153", "16, 185, 129", "167, 243, 208", "220, 252, 231"]
            return {
                x: Math.random(),
                y: Math.random(),
                r: 0.7 + Math.random() * 1.1,
                vy: -(0.0012 + Math.random() * 0.0022),
                vx: (Math.random() - 0.5) * 0.001,
                phase: Math.random() * Math.PI * 2,
                alpha: 0.14 + Math.random() * 0.22,
                rgb: colors[Math.floor(Math.random() * colors.length)]
            }
        }

        Component.onCompleted: {
            const pArr = []
            for (let i = 0; i < 16; i++) pArr.push(spawnPlume(true))
            plumes = pArr

            const sArr = []
            for (let j = 0; j < 64; j++) sArr.push(spawnSpeck(true))
            specks = sArr

            const mArr = []
            for (let k = 0; k < 16; k++) mArr.push(spawnMote())
            motes = mArr
        }

        onPaint: {
            const ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            const pad = auraRoot.outerBleed ? 40 : 0
            const dir = auraRoot.outerBleed ? 1.0 : -1.0
            const cw = width - pad * 2
            const ch = height - pad * 2
            if (cw <= 0 || ch <= 0)
                return

            const intensity = 0.35 + auraRoot.auraIntensity * 0.65

            for (let i = 0; i < plumes.length; i++) {
                const p = plumes[i]
                const env = Math.sin(p.life * Math.PI)
                if (env <= 0.02)
                    continue
                const ray = borderRay(p.theta, pad, cw, ch)
                const easeOut = Math.pow(p.life, 0.75)
                const out = (-3.0 + easeOut * p.maxOut) * dir
                const gx = ray.x + ray.dx * out - ray.dy * (p.tangDrift * easeOut)
                const gy = ray.y + ray.dy * out + ray.dx * (p.tangDrift * easeOut)
                const r = p.rad * (0.78 + 0.32 * env)

                const g = ctx.createRadialGradient(gx, gy, 1, gx, gy, r)
                g.addColorStop(0.0, "rgba(255, 255, 255, " + (0.28 * env * intensity).toFixed(3) + ")")
                g.addColorStop(0.28, "rgba(103, 232, 249, " + (0.26 * env * intensity).toFixed(3) + ")")
                g.addColorStop(0.62, "rgba(34, 197, 94, " + (0.20 * env * intensity).toFixed(3) + ")")
                g.addColorStop(1.0, "rgba(2, 44, 34, 0)")
                ctx.fillStyle = g
                ctx.beginPath()
                ctx.arc(gx, gy, r, 0, Math.PI * 2)
                ctx.fill()
            }

            for (let rc = 0; rc < 4; rc++) {
                const rx = (rc % 2 === 0) ? (pad + 14) : (width - pad - 14)
                const ry = (rc < 2) ? (pad + 14) : (height - pad - 14)
                const rr = 12 + (rc % 2) * 4 + auraRoot.auraIntensity * 4
                ctx.save()
                ctx.translate(rx, ry)
                ctx.rotate(ringPhase * (rc % 2 === 0 ? 1 : -1.3) + rc * 1.1)
                ctx.strokeStyle = "rgba(74, 222, 128, " + (0.28 * intensity).toFixed(3) + ")"
                ctx.lineWidth = 1.5
                for (let seg = 0; seg < 3; seg++) {
                    const a0 = seg * (Math.PI * 2 / 3)
                    ctx.beginPath()
                    ctx.arc(0, 0, rr, a0, a0 + 1.15)
                    ctx.stroke()
                }
                ctx.strokeStyle = "rgba(165, 243, 252, " + (0.34 * intensity).toFixed(3) + ")"
                ctx.lineWidth = 1.0
                ctx.beginPath()
                ctx.arc(0, 0, rr * 0.66, 0.3, 2.2)
                ctx.stroke()
                ctx.restore()
            }

            for (let j = 0; j < specks.length; j++) {
                const s = specks[j]
                const env = Math.sin(s.life * Math.PI)
                if (env <= 0.02)
                    continue
                const ray = borderRay(s.theta, pad, cw, ch)
                const easeOut = Math.pow(s.life, 0.72)
                const out = (-1.5 + easeOut * s.maxOut) * dir
                const sx = ray.x + ray.dx * out - ray.dy * (s.tangDrift * easeOut)
                const sy = ray.y + ray.dy * out + ray.dx * (s.tangDrift * easeOut)
                const sr = s.r * (0.55 + 0.55 * env)

                ctx.globalAlpha = (s.color === "#020604" || s.color === "#052e16") ? (env * 0.90) : (env * 0.88 * intensity)
                ctx.fillStyle = s.color
                ctx.beginPath()
                ctx.arc(sx, sy, sr, 0, Math.PI * 2)
                ctx.fill()
            }

            for (let k = 0; k < motes.length; k++) {
                const m = motes[k]
                const mx = pad + m.x * cw
                const my = pad + m.y * ch
                const pulse = 0.65 + 0.35 * Math.sin(m.phase)
                ctx.globalAlpha = m.alpha * pulse
                ctx.fillStyle = "rgb(" + m.rgb + ")"
                ctx.beginPath()
                ctx.arc(mx, my, m.r, 0, Math.PI * 2)
                ctx.fill()
            }
            ctx.globalAlpha = 1.0
        }
    }

    Timer {
        interval: 66
        running: auraRoot.active && auraRoot.visible
        repeat: true
        onTriggered: {
            glowState.alpha = 0.16 + auraRoot.auraIntensity * 0.36 + (Math.random() - 0.45) * 0.08
            glowState.rad = 14 + Math.round(auraRoot.auraIntensity * 18)
            doomCanvas.ringPhase += 0.04 + auraRoot.auraIntensity * 0.08

            const speedBoost = 0.70 + auraRoot.auraIntensity * 0.65
            for (let i = 0; i < doomCanvas.plumes.length; i++) {
                const p = doomCanvas.plumes[i]
                p.life += p.speed * speedBoost
                if (p.life >= 1.0)
                    doomCanvas.plumes[i] = doomCanvas.spawnPlume(false)
            }
            for (let j = 0; j < doomCanvas.specks.length; j++) {
                const s = doomCanvas.specks[j]
                s.life += s.speed * speedBoost
                if (s.life >= 1.0)
                    doomCanvas.specks[j] = doomCanvas.spawnSpeck(false)
            }
            for (let k = 0; k < doomCanvas.motes.length; k++) {
                const m = doomCanvas.motes[k]
                m.x += m.vx
                m.y += m.vy
                m.phase += 0.08
                if (m.y < 0) m.y = 1.0
                if (m.x < 0) m.x = 1.0
                if (m.x > 1) m.x = 0.0
            }
            doomCanvas.requestPaint()
        }
    }
}
