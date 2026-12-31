pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

import "../../services"

Item {
    id: root

    property bool enabled: true
    property bool isEnglish: false
    property bool loading: false
    property var translations: []
    property string translatedFor: ""

    readonly property string statePath: Quickshell.env("HOME") + "/.cache/quickshell/lyrics_translate_enabled"
    readonly property string currentTranslation: {
        if (!root.enabled || !root.isEnglish || !LyricsService.synced)
            return ""
        const idx = LyricsService.current
        if (idx < 0 || idx >= root.translations.length)
            return ""
        return root.translations[idx] ?? ""
    }

    function lineAt(index: int): string {
        if (!root.enabled || !root.isEnglish || index < 0 || index >= root.translations.length)
            return ""
        return root.translations[index] ?? ""
    }

    function toggle(): void {
        root.enabled = !root.enabled
        stateSaver.command = [
            "sh", "-c",
            "mkdir -p \"$HOME/.cache/quickshell\" && printf '%s' \"$1\" > \"$HOME/.cache/quickshell/lyrics_translate_enabled\"",
            "sh", root.enabled ? "1" : "0"
        ]
        stateSaver.running = false
        stateSaver.running = true
        if (root.enabled)
            root.requestTranslation()
    }

    function requestTranslation(): void {
        if (!root.enabled || !LyricsService.available || LyricsService.instrumental)
            return
        const trackKey = LyricsService.readFor
        if (trackKey === "" || trackKey === root.translatedFor)
            return
        const srcLines = LyricsService.lines ?? []
        if (srcLines.length === 0)
            return

        const texts = srcLines.map(entry => String(entry.text ?? ""))
        root.loading = true
        root.isEnglish = false
        root.translations = []
        root.translatedFor = trackKey
        proc.running = false
        proc.stdinEnabled = true
        proc.payload = JSON.stringify(texts)
        proc.running = true
    }

    Process {
        id: stateLoader
        running: true
        command: ["sh", "-c", "cat \"$HOME/.cache/quickshell/lyrics_translate_enabled\" 2>/dev/null || echo 1"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.enabled = text.trim() !== "0"
                root.requestTranslation()
            }
        }
    }

    Process {
        id: stateSaver
        running: false
    }

    Process {
        id: proc
        property string payload: "[]"
        running: false
        stdinEnabled: true
        command: ["python3", Quickshell.shellPath("scripts/translate_lyrics.py")]
        onStarted: {
            proc.write(proc.payload)
            proc.stdinEnabled = false
        }
        stdout: StdioCollector {
            onStreamFinished: {
                root.loading = false
                const txt = text.trim()
                if (!txt || !txt.startsWith("{"))
                    return
                try {
                    const data = JSON.parse(txt)
                    root.isEnglish = data.isEnglish === true
                    root.translations = data.translations ?? []
                } catch (err) {
                    console.warn("[ERROR] LyricsTranslator parse:", err)
                }
            }
        }
        onExited: {
            root.loading = false
            proc.stdinEnabled = true
        }
    }

    Connections {
        target: LyricsService
        function onAvailableChanged(): void {
            if (!LyricsService.available) {
                root.isEnglish = false
                root.translations = []
                root.translatedFor = ""
                return
            }
            root.requestTranslation()
        }
        function onReadForChanged(): void {
            root.requestTranslation()
        }
    }
}
