import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Qt5Compat.GraphicalEffects
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as Plasma5Support
import org.kde.plasma.private.mpris as Mpris

WallpaperItem {
    id: root

    Plasma5Support.DataSource {
        id: syncExecSource
        engine: "executable"
        connectedSources: []
        onNewData: function(sourceName, data) {
            disconnectSource(sourceName)
        }
    }

    function setAllScreensMusicMode(enable) {
        if (root.configuration) {
            root.configuration.MusicMode = enable
        }
        var cmd = "/home/alanxotla/.local/bin/toggle_music_wallpaper.sh " + (enable ? "on " : "off ") + Date.now()
        syncExecSource.connectSource(cmd)
    }

    // Configuration properties
    readonly property bool configMusicMode: root.configuration ? (root.configuration.MusicMode === true || root.configuration.MusicMode === "true") : false
    readonly property string defaultWallpaperPath: root.configuration && root.configuration.DefaultWallpaper ? root.configuration.DefaultWallpaper : "file:///home/alanxotla/.local/share/wallpapers/PerroAzul/contents/images/1920x1200.png"

    // MPRIS Connection
    Mpris.Mpris2Model {
        id: mprisModel
        onCurrentPlayerChanged: root._updateActivePlayer()
        onDataChanged: root._updateActivePlayer()
        onRowsInserted: root._updateActivePlayer()
        onRowsRemoved: root._updateActivePlayer()
        onModelReset: root._updateActivePlayer()
        onLayoutChanged: root._updateActivePlayer()
    }

    property var activePlayer: null

    function _updateActivePlayer() {
        const CONTAINER_ROLE = Qt.UserRole + 1
        var chosen = null
        for (var i = 0; i < mprisModel.rowCount(); i++) {
            var p = mprisModel.data(mprisModel.index(i, 0), CONTAINER_ROLE)
            if (p && (p.track || p.artist) && p.playbackStatus === Mpris.PlaybackStatus.Playing) {
                chosen = p
                break
            }
        }
        if (!chosen) {
            var cp = mprisModel.currentPlayer
            if (cp && (cp.track || cp.artist)) {
                chosen = cp
            }
        }
        if (!chosen) {
            for (var j = 0; j < mprisModel.rowCount(); j++) {
                var p2 = mprisModel.data(mprisModel.index(j, 0), CONTAINER_ROLE)
                if (p2 && (p2.track || p2.artist)) {
                    chosen = p2
                    break
                }
            }
        }
        root.activePlayer = chosen
    }

    Component.onCompleted: {
        _updateActivePlayer()
    }

    readonly property string track: activePlayer?.track ?? ""
    readonly property string artist: activePlayer?.artist ?? ""
    readonly property string album: activePlayer?.album ?? ""
    readonly property string rawArtUrl: activePlayer?.artUrl ?? ""
    readonly property int playbackStatus: activePlayer?.playbackStatus ?? 0
    readonly property bool isPlaying: playbackStatus === Mpris.PlaybackStatus.Playing
    readonly property real length: activePlayer?.length ?? 0
    property real position: activePlayer?.position ?? 0

    // ── Local position ticker for smooth playback progression ───────────
    property real _lastPosTick: 0
    Timer {
        id: posTimer
        interval: 100
        running: root.isPlaying && root.length > 0 && root.effectiveMusicMode
        repeat: true
        onTriggered: {
            var now = Date.now()
            if (root._lastPosTick > 0) {
                root.position += (now - root._lastPosTick) * 1000
                if (root.position > root.length) root.position = root.length
            }
            root._lastPosTick = now
        }
    }

    onIsPlayingChanged: {
        root._lastPosTick = Date.now()
        if (activePlayer) root.position = activePlayer.position
    }

    readonly property bool effectiveMusicMode: configMusicMode && (track !== "" || isPlaying)

    function formatTime(microSeconds) {
        if (!microSeconds || microSeconds <= 0) return "0:00"
        var totalSec = Math.floor(microSeconds / 1000000)
        var min = Math.floor(totalSec / 60)
        var sec = totalSec % 60
        return min + ":" + (sec < 10 ? "0" + sec : sec)
    }

    // ── Album Art Color Sampling ────────────────────────────────────────
    property color _sampledTint: "#000000"
    property color _sampledGradientTop: "#1A1B1E"
    property color _sampledGradientBottom: "#0E0F11"
    property color _sampledPrimaryColor: "#00d2d3"
    property bool _hasSampledColor: false
    property string _lastSampledUrl: ""

    function _hslToRgb(h, s, l) {
        var c = (1 - Math.abs(2 * l - 1)) * s
        var x = c * (1 - Math.abs((h * 6) % 2 - 1))
        var m = l - c / 2
        var r, g, b
        switch (Math.floor(h * 6) % 6) {
            case 0: r = c; g = x; b = 0; break
            case 1: r = x; g = c; b = 0; break
            case 2: r = 0; g = c; b = x; break
            case 3: r = 0; g = x; b = c; break
            case 4: r = x; g = 0; b = c; break
            case 5: r = c; g = 0; b = x; break
        }
        return Qt.rgba(r + m, g + m, b + m, 1.0)
    }

    function _rgbToHsl(r, g, b) {
        var mx = Math.max(r, g, b), mn = Math.min(r, g, b)
        var l = (mx + mn) / 2, s = 0, h = 0
        if (mx !== mn) {
            var dd = mx - mn
            s = l > 0.5 ? dd / (2 - mx - mn) : dd / (mx + mn)
            if (mx === r)      h = ((g - b) / dd + (g < b ? 6 : 0)) / 6
            else if (mx === g) h = ((b - r) / dd + 2) / 6
            else               h = ((r - g) / dd + 4) / 6
        }
        return { h: h, s: s, l: l }
    }

    onRawArtUrlChanged: {
        if (rawArtUrl !== "" && rawArtUrl !== _lastSampledUrl) {
            sampleCanvas.loadImage(rawArtUrl)
        }
    }

    Canvas {
        id: sampleCanvas
        width: 64
        height: 64
        visible: false

        Component.onCompleted: {
            if (root.rawArtUrl !== "") loadImage(root.rawArtUrl)
        }

        onImageLoaded: {
            if (root.rawArtUrl !== "" && root.rawArtUrl !== root._lastSampledUrl) {
                root._lastSampledUrl = root.rawArtUrl
                requestPaint()
            }
        }

        onPaint: {
            var url = root.rawArtUrl
            if (!url || !isImageLoaded(url)) return

            var ctx = getContext("2d")
            ctx.reset()
            ctx.drawImage(url, 0, 0, 64, 64)

            var imgData = ctx.getImageData(0, 0, 64, 64)
            var d = imgData.data
            var pixels = []
            for (var i = 0; i < d.length; i += 4) {
                if (d[i+3] < 128) continue
                pixels.push([d[i], d[i+1], d[i+2]])
            }
            if (pixels.length === 0) return

            function medianCut(px, depth) {
                if (depth === 0 || px.length === 0) {
                    var rS = 0, gS = 0, bS = 0
                    for (var j = 0; j < px.length; j++) {
                        rS += px[j][0]; gS += px[j][1]; bS += px[j][2]
                    }
                    var n = px.length || 1
                    return [{ r: rS/n/255, g: gS/n/255, b: bS/n/255, count: px.length }]
                }
                var rMin = 255, rMax = 0, gMin = 255, gMax = 0, bMin = 255, bMax = 0
                for (var j = 0; j < px.length; j++) {
                    var p = px[j]
                    if (p[0] < rMin) rMin = p[0]; if (p[0] > rMax) rMax = p[0]
                    if (p[1] < gMin) gMin = p[1]; if (p[1] > gMax) gMax = p[1]
                    if (p[2] < bMin) bMin = p[2]; if (p[2] > bMax) bMax = p[2]
                }
                var rR = rMax - rMin, gR = gMax - gMin, bR = bMax - bMin
                var ch = rR >= gR && rR >= bR ? 0 : (gR >= bR ? 1 : 2)
                px.sort(function(a, b) { return a[ch] - b[ch] })
                var mid = Math.floor(px.length / 2)
                return medianCut(px.slice(0, mid), depth - 1).concat(medianCut(px.slice(mid), depth - 1))
            }

            var buckets = medianCut(pixels, 3)
            var accentIdx = 0, maxSat = -1
            for (var i = 0; i < buckets.length; i++) {
                var hsl = root._rgbToHsl(buckets[i].r, buckets[i].g, buckets[i].b)
                buckets[i].h = hsl.h; buckets[i].s = hsl.s; buckets[i].l = hsl.l
                var score = hsl.s * (0.3 + 0.7 * (1 - Math.abs(2 * hsl.l - 1)))
                if (score > maxSat) { maxSat = score; accentIdx = i }
            }

            var sorted = buckets.slice().sort(function(a, b) { return b.count - a.count })
            var dominant = sorted[0]
            var secondary = sorted.length > 1 ? sorted[1] : sorted[0]
            var accent = buckets[accentIdx]

            var avgSat = 0
            for (var j = 0; j < buckets.length; j++) avgSat += buckets[j].s
            avgSat /= buckets.length
            var isMono = avgSat < 0.12

            if (isMono) {
                root._sampledTint = root._hslToRgb(0, 0, Math.min(dominant.l, 0.30))
                root._sampledGradientTop = root._hslToRgb(0, 0, 0.15 + dominant.l * 0.35)
                root._sampledGradientBottom = root._hslToRgb(0, 0, 0.06 + dominant.l * 0.20)
                root._sampledPrimaryColor = "#ffffff"
            } else {
                root._sampledTint = root._hslToRgb(accent.h, Math.min(accent.s, 0.5), Math.min(accent.l, 0.30))
                root._sampledGradientTop = root._hslToRgb(dominant.h, Math.max(dominant.s, 0.30), 0.15 + dominant.l * 0.35)
                root._sampledGradientBottom = root._hslToRgb(secondary.h !== dominant.h ? secondary.h : dominant.h, Math.max(secondary.s, 0.25), 0.06 + secondary.l * 0.20)
                root._sampledPrimaryColor = root._hslToRgb(accent.h, Math.max(accent.s, 0.65), Math.max(accent.l, 0.65))
            }
            root._hasSampledColor = true
        }
    }

    // ── Base Background: Default Wallpaper ──────────────────────────────
    Image {
        id: baseWallpaper
        anchors.fill: parent
        source: root.defaultWallpaperPath
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: true
    }

    // ── Music Mode Container with smooth crossfade ───────────────────────
    Item {
        id: musicContainer
        anchors.fill: parent
        opacity: root.effectiveMusicMode ? 1.0 : 0.0
        visible: opacity > 0.0

        Behavior on opacity {
            NumberAnimation { duration: 500; easing.type: Easing.InOutQuad }
        }

        // 1. Ambient Blurred Album Art Background
        Image {
            id: ambientBg
            anchors.fill: parent
            source: root.rawArtUrl
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            scale: root.isPlaying ? 1.06 : 1.02

            Behavior on scale {
                NumberAnimation { duration: 6000; easing.type: Easing.InOutSine }
            }
        }

        MultiEffect {
            anchors.fill: ambientBg
            source: ambientBg
            blurEnabled: true
            blur: 0.85
            blurMax: 70
            saturation: 0.35
            brightness: -0.25
        }

        // 2. Tinted Desvanecido Overlay with the Music's Mood
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0.8) }
                GradientStop { position: 0.25; color: Qt.rgba(root._sampledGradientTop.r, root._sampledGradientTop.g, root._sampledGradientTop.b, 0.5) }
                GradientStop { position: 0.75; color: Qt.rgba(root._sampledGradientBottom.r, root._sampledGradientBottom.g, root._sampledGradientBottom.b, 0.6) }
                GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.88) }
            }
        }

        // Soft Radial Vignette for clean contrast
        RadialGradient {
            anchors.fill: parent
            horizontalRadius: width * 0.65
            verticalRadius: height * 0.65
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0.05) }
                GradientStop { position: 0.65; color: Qt.rgba(0, 0, 0, 0.5) }
                GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.85) }
            }
        }

        // 3. Audio Spectrum Visualizer (Directly ABOVE the music stage)
        Item {
            id: spectrumContainer
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: stageCard.top
            anchors.bottomMargin: 24
            width: Math.min(760, parent.width * 0.7)
            height: 90

            property int barCount: 36
            property var heights: []
            property real tick: 0

            // Smooth rhythmic beat simulator
            Timer {
                interval: 40 // 25 fps
                running: root.effectiveMusicMode && root.isPlaying
                repeat: true
                onTriggered: {
                    spectrumContainer.tick += 0.12
                    var arr = []
                    var count = spectrumContainer.barCount
                    var t = spectrumContainer.tick

                    // Rhythmic beat pulses (bass, snare, highs)
                    var bassKick = Math.pow(Math.max(0, Math.sin(t * 1.8)), 4) * 0.95
                    var snareHit = Math.pow(Math.max(0, Math.sin(t * 0.9 + 1.2)), 3) * 0.75
                    var midFlow = (Math.sin(t * 2.5) * 0.3 + 0.3)

                    for (var i = 0; i < count; i++) {
                        // Symmetrical bell curve from center
                        var centerDist = Math.abs(i - (count - 1) / 2.0) / ((count - 1) / 2.0)
                        var baseWeight = 1.0 - Math.pow(centerDist, 1.4) * 0.6

                        // Bass in center, highs on edges
                        var freqVal = (centerDist < 0.4)
                            ? bassKick * 0.8 + Math.random() * 0.25
                            : (centerDist < 0.75 ? snareHit * 0.7 + midFlow * 0.3 + Math.random() * 0.2 : midFlow * 0.5 + Math.random() * 0.35)

                        var h = Math.min(1.0, Math.max(0.06, freqVal * baseWeight))
                        arr.push(h)
                    }
                    spectrumContainer.heights = arr
                }
            }

            // Fallback decay when paused
            Timer {
                interval: 50
                running: root.effectiveMusicMode && !root.isPlaying
                repeat: true
                onTriggered: {
                    var arr = []
                    var vals = spectrumContainer.heights
                    for (var i = 0; i < spectrumContainer.barCount; i++) {
                        var cur = (vals && i < vals.length) ? vals[i] : 0.05
                        arr.push(Math.max(0.04, cur * 0.85))
                    }
                    spectrumContainer.heights = arr
                }
            }

            Row {
                anchors.centerIn: parent
                spacing: Math.max(3, (spectrumContainer.width - (spectrumContainer.barCount * 8)) / (spectrumContainer.barCount - 1))

                Repeater {
                    model: spectrumContainer.barCount

                    Item {
                        width: 8
                        height: spectrumContainer.height

                        // Visualizer Bar with glowing rounded caps
                        Rectangle {
                            anchors.bottom: parent.bottom
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: parent.width
                            radius: width / 2

                            property real _val: {
                                var vals = spectrumContainer.heights
                                return (vals && index < vals.length) ? vals[index] : 0.06
                            }

                            height: Math.max(8, _val * spectrumContainer.height)

                            // Gradient from sampled music color to bright glowing white/tint at the tip
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: "#ffffff" }
                                GradientStop { position: 0.35; color: root._sampledPrimaryColor }
                                GradientStop { position: 1.0; color: Qt.darker(root._sampledPrimaryColor, 1.4) }
                            }

                            Behavior on height {
                                NumberAnimation {
                                    duration: 55
                                    easing.type: Easing.OutQuad
                                }
                            }
                        }
                    }
                }
            }
        }

        // 4. Stage Card: Album Cover, Title, Artist, Duration
        Item {
            id: stageCard
            anchors.centerIn: parent
            width: Math.min(840, parent.width * 0.75)
            height: 380

            RowLayout {
                anchors.fill: parent
                spacing: 48

                // Album Art Card
                Item {
                    Layout.preferredWidth: 320
                    Layout.preferredHeight: 320
                    Layout.alignment: Qt.AlignVCenter

                    Rectangle {
                        id: albumArtFrame
                        anchors.fill: parent
                        radius: 24
                        color: "#1c1c1e"
                        clip: true
                        border.color: root._sampledPrimaryColor
                        border.width: 2.0

                        Image {
                            anchors.fill: parent
                            source: root.rawArtUrl
                            fillMode: Image.PreserveAspectCrop
                            smooth: true
                            mipmap: true
                            visible: root.rawArtUrl !== ""
                        }

                        // Glass reflection highlight
                        Rectangle {
                            anchors.top: parent.top
                            anchors.left: parent.left
                            anchors.right: parent.right
                            height: parent.height * 0.4
                            radius: 24
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.28) }
                                GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 0.0) }
                            }
                        }
                    }
                }

                // Metadata Column (Title, Artist, Album, Progress bar)
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 12

                    // Track Title
                    Text {
                        Layout.fillWidth: true
                        text: root.track !== "" ? root.track : "Sin reproducción"
                        font.family: "SF Pro Display"
                        font.pixelSize: 34
                        font.weight: Font.Bold
                        color: "white"
                        elide: Text.ElideRight
                        style: Text.Raised
                        styleColor: Qt.rgba(0, 0, 0, 0.6)
                    }

                    // Artist Name (tinted with music color)
                    Text {
                        Layout.fillWidth: true
                        text: root.artist !== "" ? root.artist : "Desconocido"
                        font.family: "SF Pro Text"
                        font.pixelSize: 22
                        font.weight: Font.DemiBold
                        color: root._sampledPrimaryColor
                        elide: Text.ElideRight
                    }

                    // Album Name
                    Text {
                        Layout.fillWidth: true
                        text: root.album
                        font.family: "SF Pro Text"
                        font.pixelSize: 16
                        color: Qt.rgba(1, 1, 1, 0.6)
                        elide: Text.ElideRight
                        visible: root.album !== ""
                    }

                    Item { Layout.preferredHeight: 18 }

                    // Progress Bar
                    Item {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 10

                        Rectangle {
                            id: trackBg
                            anchors.fill: parent
                            radius: 5
                            color: Qt.rgba(1, 1, 1, 0.2)

                            Rectangle {
                                id: trackFill
                                anchors.left: parent.left
                                anchors.top: parent.top
                                anchors.bottom: parent.bottom
                                radius: 5
                                width: root.length > 0 ? Math.max(10, parent.width * Math.min(1.0, root.position / root.length)) : 0
                                gradient: Gradient {
                                    orientation: Gradient.Horizontal
                                    GradientStop { position: 0.0; color: Qt.lighter(root._sampledPrimaryColor, 1.2) }
                                    GradientStop { position: 1.0; color: root._sampledPrimaryColor }
                                }
                            }
                        }
                    }

                    // Timestamps (Current position / Total duration)
                    RowLayout {
                        Layout.fillWidth: true

                        Text {
                            text: root.formatTime(root.position)
                            font.family: "SF Pro Text"
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            color: Qt.rgba(1, 1, 1, 0.8)
                        }

                        Item { Layout.fillWidth: true }

                        Text {
                            text: root.formatTime(root.length)
                            font.family: "SF Pro Text"
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            color: Qt.rgba(1, 1, 1, 0.5)
                        }
                    }
                }
            }
        }

        // Close / Minimize Hint Pill (bottom center)
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 24
            width: 230
            height: 38
            radius: 19
            color: Qt.rgba(0, 0, 0, 0.55)
            border.color: Qt.rgba(1, 1, 1, 0.25)
            border.width: 1

            Text {
                anchors.centerIn: parent
                text: "✕  Volver al fondo normal"
                font.family: "SF Pro Text"
                font.pixelSize: 13
                font.weight: Font.Medium
                color: Qt.rgba(1, 1, 1, 0.85)
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    root.setAllScreensMusicMode(false)
                }
            }
        }
    }

    // Double-click on empty wallpaper toggles music mode
    MouseArea {
        anchors.fill: parent
        z: -1
        onDoubleClicked: {
            root.setAllScreensMusicMode(!root.configMusicMode)
        }
    }
}
