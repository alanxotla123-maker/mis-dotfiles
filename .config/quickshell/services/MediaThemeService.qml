pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

import "."
import "../theme"

Singleton {
    id: root

    readonly property string haystack: MediaService.available
        ? `${MediaService.title} ${MediaService.artist} ${MediaService.album}`.toLowerCase()
        : ""

    readonly property bool isSpiderVerse: {
        if (!MediaService.available || root.haystack.trim() === "")
            return false
        const directKeywords = [
            "spider-verse", "spiderverse", "spider verse",
            "into the spider", "across the spider", "beyond the spider",
            "miles morales", "gwen stacy", "spider-gwen", "spider gwen",
            "spider-punk", "spider punk", "hobie brown", "pavitr",
            "spider-ham", "spider-noir", "spider noir", "peni parker",
            "miguel o'hara", "miguel ohara", "spider-society", "spider society",
            "what's up danger", "whats up danger", "am i dreaming",
            "nas morales", "silk & cologne", "metro boomin presents spider",
            "danger (spider)"
        ]
        for (const kw of directKeywords) {
            if (root.haystack.indexOf(kw) !== -1)
                return true
        }
        // Across the Spider-Verse OST (YouTube videos omit the album name)
        if (root.haystack.indexOf("metro boomin") !== -1) {
            const acrossTracks = [
                "annihilate", "am i dreaming", "all the way live", "danger",
                "hummingbird", "calling", "silk & cologne", "link up",
                "self love", "home", "nonviolent communication",
                "gimme a chance", "nas morales", "another dimension"
            ]
            for (const track of acrossTracks) {
                if (root.haystack.indexOf(track) !== -1)
                    return true
            }
        }
        // Into the Spider-Verse OST (YouTube videos omit the album name)
        const intoPairs = [
            ["sunflower", "post malone"],
            ["sunflower", "swae lee"],
            ["scared of the dark", "lil wayne"],
            ["scared of the dark", "ty dolla"],
            ["way up", "jaden"],
            ["start a riot", "duckwrth"],
            ["elevate", "dj khaled"],
            ["hide", "juice wrld"],
            ["familia", "nicki minaj"],
            ["mona lisa", "dominic fike"]
        ]
        for (const pair of intoPairs) {
            if (root.haystack.indexOf(pair[0]) !== -1 && root.haystack.indexOf(pair[1]) !== -1)
                return true
        }
        return false
    }

    readonly property string spiderVerseFilm: {
        if (!root.isSpiderVerse)
            return ""
        if (root.haystack.indexOf("beyond the spider") !== -1)
            return "beyond"
        if (root.haystack.indexOf("across the spider") !== -1
                || root.haystack.indexOf("metro boomin") !== -1
                || root.haystack.indexOf("am i dreaming") !== -1
                || root.haystack.indexOf("hummingbird") !== -1
                || root.haystack.indexOf("annihilate") !== -1
                || root.haystack.indexOf("self love") !== -1
                || root.haystack.indexOf("mona lisa") !== -1
                || root.haystack.indexOf("miguel") !== -1)
            return "across"
        if (root.haystack.indexOf("into the spider") !== -1
                || root.haystack.indexOf("what's up danger") !== -1
                || root.haystack.indexOf("whats up danger") !== -1
                || root.haystack.indexOf("sunflower") !== -1
                || root.haystack.indexOf("scared of the dark") !== -1)
            return "into"
        return ""
    }

    readonly property string spiderVerseArtUrl: {
        if (root.spiderVerseFilm === "beyond")
            return "file://" + Quickshell.shellPath("assets/media/beyond-spiderverse-bg.jpg")
        if (root.spiderVerseFilm === "across")
            return "file://" + Quickshell.shellPath("assets/media/across-spiderverse-logo.png")
        if (root.spiderVerseFilm === "into")
            return "file://" + Quickshell.shellPath("assets/media/into-spiderverse-logo.png")
        return "file://" + Quickshell.shellPath("assets/media/miles-spider-graffiti.png")
    }

    readonly property bool isSpiderMan: {
        if (!MediaService.available || root.haystack.trim() === "")
            return false
        if (root.isSpiderVerse)
            return true
        const keywords = [
            "spider-man", "spiderman", "spider man", "spider.man", "spider_man",
            "hombre araña", "hombre arana", "peter parker", "tu amigo y vecino"
        ]
        for (const kw of keywords) {
            if (root.haystack.indexOf(kw) !== -1)
                return true
        }
        return root.haystack.indexOf("spider") !== -1
            && root.haystack.indexOf("brand new day") !== -1
    }

    readonly property bool isBabyxxitaMor: {
        if (!MediaService.available || root.haystack.trim() === "")
            return false
        const h = root.haystack
        const directKeywords = [
            "babyxxita", "babyxta", "bbysita mor", "green print",
            "romansexx", "dualingo", "gs2 vol 2", "gs2 vol. 2",
            "gs vol. 2", "gs vol 2"
        ]
        for (const kw of directKeywords) {
            if (h.indexOf(kw) !== -1)
                return true
        }
        const byCollabArtist = h.indexOf("feid") !== -1
            || h.indexOf("ferxxo") !== -1
            || h.indexOf("alvaro diaz") !== -1
            || h.indexOf("álvaro díaz") !== -1
            || h.indexOf("alvarito") !== -1
        if (byCollabArtist) {
            const trackKeywords = ["lagrimita", "los tuyos si", "los tuyos sí"]
            for (const tk of trackKeywords) {
                if (h.indexOf(tk) !== -1)
                    return true
            }
        }
        return false
    }

    readonly property string themeIconUrl: {
        if (root.isSpiderVerse)
            return "file://" + Quickshell.shellPath("assets/media/miles-spider-logo.png")
        if (root.isSpiderMan)
            return "file://" + Quickshell.shellPath("assets/media/spiderman.png")
        if (root.isBabyxxitaMor)
            return "file://" + Quickshell.shellPath("assets/media/babyxxita-mor.png")
        return ""
    }

    readonly property bool themeIconIsSquareArt: root.isBabyxxitaMor

    readonly property bool isDoomsday: MediaService.available
        && /\bdoom\b|doomsday|doctor\s+doom|dr\.?\s*doom|mf\s+doom|latveria/i.test(root.haystack)

    readonly property bool isPolarExpress: MediaService.available
        && (root.haystack.indexOf("polar express") !== -1
            || root.haystack.indexOf("expreso polar") !== -1)

    readonly property bool isChristmas: {
        if (!MediaService.available || root.haystack.trim() === "")
            return false
        if (root.isPolarExpress)
            return true
        const keywords = [
            "christmas", "navidad", "navideñ", "xmas", "santa", "jingle",
            "mistletoe", "silent night", "noche de paz", "let it snow",
            "winter wonderland", "rudolph", "frosty", "grinch", "sleigh",
            "rockin' around", "holly jolly", "villancico", "burrito sabanero",
            "carol of the bells", "silver bells", "o holy night", "noel",
            "underneath the tree"
        ]
        for (const kw of keywords) {
            if (root.haystack.indexOf(kw) !== -1)
                return true
        }
        return false
    }

    readonly property bool hasSpecialTheme: root.isSpiderVerse || root.isSpiderMan || root.isBabyxxitaMor || root.isDoomsday || root.isChristmas

    property bool hasPalette: false
    property color dynamicPrimary: Theme.accent
    property color dynamicSecondary: Theme.accent
    property color dynamicAccent: Theme.accent
    property string cachedArtUrl: ""
    property string _lastQueriedArt: ""

    readonly property string resolvedArtUrl: root.cachedArtUrl !== "" ? root.cachedArtUrl : MediaService.artUrl
    readonly property string markArtUrl: root.themeIconUrl !== "" ? root.themeIconUrl : root.resolvedArtUrl

    readonly property color targetPrimary: {
        if (root.isDoomsday)
            return "#10b981"
        if (root.isPolarExpress)
            return "#f59e0b"
        if (root.isChristmas)
            return "#ef4444"
        if (root.isSpiderVerse)
            return root.hasPalette ? root.dynamicPrimary : "#ff2d55"
        if (root.isSpiderMan)
            return "#e23636"
        if (root.isBabyxxitaMor)
            return "#22c55e"
        if (root.hasPalette && MediaService.artUrl !== "")
            return root.dynamicPrimary
        return Theme.accent
    }

    readonly property color targetSecondary: {
        if (root.isDoomsday)
            return "#34d399"
        if (root.isPolarExpress)
            return "#fde68a"
        if (root.isChristmas)
            return "#f87171"
        if (root.isSpiderVerse)
            return root.hasPalette ? root.dynamicSecondary : "#00e5ff"
        if (root.isSpiderMan)
            return "#1d4ed8"
        if (root.isBabyxxitaMor)
            return "#9333ea"
        if (root.hasPalette && MediaService.artUrl !== "")
            return root.dynamicSecondary
        return Qt.lighter(root.targetPrimary, 1.2)
    }

    readonly property color targetTertiary: {
        if (root.isDoomsday)
            return "#67e8f9"
        if (root.isPolarExpress)
            return "#fef3c7"
        if (root.isChristmas)
            return "#fca5a5"
        if (root.isSpiderVerse)
            return root.hasPalette ? root.dynamicAccent : "#a855f7"
        if (root.isSpiderMan)
            return "#ff4d4d"
        if (root.isBabyxxitaMor)
            return "#ff6b1a"
        if (root.hasPalette && MediaService.artUrl !== "")
            return root.dynamicAccent
        return Qt.lighter(root.targetSecondary, 1.2)
    }

    property color accentColor: root.targetPrimary
    property color secondaryColor: root.targetSecondary
    property color tertiaryColor: root.targetTertiary

    readonly property var palette: [root.accentColor, root.secondaryColor, root.tertiaryColor]

    Behavior on accentColor { ColorAnimation { duration: 480; easing.type: Easing.InOutQuad } }
    Behavior on secondaryColor { ColorAnimation { duration: 480; easing.type: Easing.InOutQuad } }
    Behavior on tertiaryColor { ColorAnimation { duration: 480; easing.type: Easing.InOutQuad } }

    function refreshPalette(): void {
        const art = MediaService.artUrl
        if (!MediaService.available || art === "") {
            root.hasPalette = false
            root.cachedArtUrl = ""
            root._lastQueriedArt = ""
            return
        }
        if (art === root._lastQueriedArt)
            return
        root._lastQueriedArt = art
        paletteProc.running = false
        paletteProc.command = ["python3", Quickshell.shellPath("scripts/media_palette.py"), art]
        paletteProc.running = true
    }

    Connections {
        target: MediaService

        function onArtUrlChanged(): void {
            root.refreshPalette()
        }

        function onAvailableChanged(): void {
            root.refreshPalette()
        }
    }

    Component.onCompleted: root.refreshPalette()

    readonly property Process paletteProc: Process {
        stdout: SplitParser {
            splitMarker: "\n"
            onRead: line => {
                const trimmed = line.trim()
                if (!trimmed)
                    return
                try {
                    const data = JSON.parse(trimmed)
                    if (data.primary) {
                        root.dynamicPrimary = data.primary
                        root.dynamicSecondary = data.secondary || data.primary
                        root.dynamicAccent = data.accent || data.secondary || data.primary
                        root.cachedArtUrl = data.localArt || ""
                        root.hasPalette = true
                    }
                } catch (e) {}
            }
        }
    }
}
