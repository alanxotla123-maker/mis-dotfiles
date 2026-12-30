pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

import "."

Singleton {
    id: root

    readonly property bool active: MediaService.available
        && (MediaThemeService.hasPalette || MediaThemeService.hasSpecialTheme)
        && !SettingsService.gameMode

    readonly property color c1: MediaThemeService.targetPrimary
    readonly property color c2: MediaThemeService.targetSecondary
    readonly property color c3: MediaThemeService.targetTertiary
    readonly property bool playing: MediaService.playing
    readonly property bool spiderGlitch: root.active && root.playing && MediaThemeService.isSpiderVerse

    property string lastScript: ""
    property int glitchStepsLeft: 0
    property int glitchFrame: 0

    readonly property var glitchPalettes: [
        ["rgba(ff2d8fff)", "rgba(00e5ffff)", "rgba(080312ff)", "rgba(ff2d8fff)"],
        ["rgba(00e5ffff)", "rgba(ffffffff)", "rgba(ff006eff)", "rgba(00e5ffff)"],
        ["rgba(ff006eff)", "rgba(39ff14ff)", "rgba(05010aff)", "rgba(00e5ffff)"],
        ["rgba(ffffffff)", "rgba(ff2d8fff)", "rgba(00e5ffff)", "rgba(07030fff)"]
    ]

    function byteHex(channel: real): string {
        const clamped = Math.max(0, Math.min(255, Math.round(channel * 255)))
        const hex = clamped.toString(16)
        return hex.length < 2 ? "0" + hex : hex
    }

    function toRgba(c: color, alphaHex: string): string {
        return `rgba(${root.byteHex(c.r)}${root.byteHex(c.g)}${root.byteHex(c.b)}${alphaHex})`
    }

    function gradientStops(alphaHex: string): string {
        const glow = Qt.lighter(root.c2, 1.38)
        const shadow = Qt.darker(root.c1, 3.0)
        return `{ "${root.toRgba(root.c1, alphaHex)}", "${root.toRgba(glow, alphaHex)}", "${root.toRgba(shadow, alphaHex)}", "${root.toRgba(root.c3, alphaHex)}" }`
    }

    function buildScript(): string {
        if (!root.active) {
            return `hl.animation({ leaf = "borderangle", enabled = false }) `
                + `hl.config({ general = { border_size = 2, col = { active_border = "rgba(5e7bc7ff)", inactive_border = "rgba(0a101f88)" } } })`
        }

        const activeAlpha = root.playing ? "ff" : "cc"
        const inactiveAlpha = root.playing ? "ee" : "aa"
        const activeStops = root.gradientStops(activeAlpha)
        const inactiveStops = root.gradientStops(inactiveAlpha)
        const spin = root.playing
            ? `hl.curve("borderSpin", { type = "bezier", points = { {0, 0}, {1, 1} } }) hl.animation({ leaf = "borderangle", enabled = true, speed = 30, bezier = "borderSpin", style = "loop" })`
            : `hl.animation({ leaf = "borderangle", enabled = false })`
        const gen = `hl.config({ general = { border_size = 3, col = { active_border = { colors = ${activeStops}, angle = 45 }, inactive_border = { colors = ${inactiveStops}, angle = 45 } } } })`
        return `${spin} ${gen}`
    }

    function buildGlitchScript(frame: int): string {
        const pal = root.glitchPalettes[frame % root.glitchPalettes.length]
        const stops = `{ "${pal[0]}", "${pal[1]}", "${pal[2]}", "${pal[3]}" }`
        const angles = [12, 168, 92, 295, 210, 48]
        const angle = angles[Math.floor(Math.random() * angles.length)]
        return `hl.animation({ leaf = "borderangle", enabled = false }) `
            + `hl.config({ general = { border_size = 3, col = { active_border = { colors = ${stops}, angle = ${angle} }, inactive_border = { colors = ${stops}, angle = ${angle} } } } })`
    }

    function execEval(script: string): void {
        setter.running = false
        setter.command = ["hyprctl", "eval", script]
        setter.running = true
    }

    function push(force: bool): void {
        const script = root.buildScript()
        if (!force && script === root.lastScript)
            return
        root.lastScript = script
        root.execEval(script)
    }

    function scheduleNextBurst(): void {
        glitchIdle.interval = 900 + Math.floor(Math.random() * 1400)
        glitchIdle.restart()
    }

    function startGlitchBurst(): void {
        if (!root.spiderGlitch)
            return
        root.glitchStepsLeft = 3 + Math.floor(Math.random() * 2)
        root.glitchFrame = Math.floor(Math.random() * root.glitchPalettes.length)
        glitchStep.interval = 1
        glitchStep.restart()
    }

    readonly property Process setter: Process {
        stderr: StdioCollector {
            onStreamFinished: {
                const err = text.trim()
                if (err)
                    console.warn("[BrowserBorderService] stderr:", err)
            }
        }
    }

    readonly property Timer debounce: Timer {
        interval: 80
        repeat: false
        onTriggered: root.push(false)
    }

    readonly property Timer glitchIdle: Timer {
        interval: 1400
        repeat: false
        running: root.spiderGlitch
        onTriggered: root.startGlitchBurst()
    }

    readonly property Timer glitchStep: Timer {
        interval: 65
        repeat: false
        onTriggered: {
            if (!root.spiderGlitch || root.glitchStepsLeft <= 0) {
                root.glitchStepsLeft = 0
                root.push(true)
                if (root.spiderGlitch)
                    root.scheduleNextBurst()
                return
            }
            root.execEval(root.buildGlitchScript(root.glitchFrame))
            root.glitchFrame += 1
            root.glitchStepsLeft -= 1
            glitchStep.interval = 50 + Math.floor(Math.random() * 45)
            glitchStep.restart()
        }
    }

    onSpiderGlitchChanged: {
        glitchStep.stop()
        root.glitchStepsLeft = 0
        if (root.spiderGlitch) {
            root.startGlitchBurst()
        } else {
            glitchIdle.stop()
            root.push(true)
        }
    }

    onActiveChanged: root.debounce.restart()
    onC1Changed: root.debounce.restart()
    onC2Changed: root.debounce.restart()
    onC3Changed: root.debounce.restart()
    onPlayingChanged: root.debounce.restart()

    Connections {
        target: Hyprland
        function onRawEvent(event): void {
            if (event.name === "configreloaded")
                root.push(true)
        }
    }

    Component.onCompleted: {
        root.debounce.restart()
        if (root.spiderGlitch)
            root.scheduleNextBurst()
    }
}
