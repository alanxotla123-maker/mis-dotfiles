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

    property string lastScript: ""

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
            ? `hl.curve("borderSpin", { type = "bezier", points = { {0, 0}, {1, 1} } }) hl.animation({ leaf = "borderangle", enabled = true, speed = 22, bezier = "borderSpin", style = "loop" })`
            : `hl.animation({ leaf = "borderangle", enabled = false })`
        const gen = `hl.config({ general = { border_size = 3, col = { active_border = { colors = ${activeStops}, angle = 45 }, inactive_border = { colors = ${inactiveStops}, angle = 45 } } } })`
        return `${spin} ${gen}`
    }

    function push(force: bool): void {
        const script = root.buildScript()
        if (!force && script === root.lastScript)
            return
        root.lastScript = script
        setter.running = false
        setter.command = ["hyprctl", "eval", script]
        setter.running = true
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

    Component.onCompleted: root.debounce.restart()
}
