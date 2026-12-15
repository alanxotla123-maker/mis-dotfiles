pragma ComponentBehavior: Bound

import QtQuick
import Qt5Compat.GraphicalEffects
import Quickshell

import "../../theme"
import "../../services"
import "../../components/media"

Rectangle {
    id: root

    property string family: "4x2"
    property var ink: DesktopService.inkFor(null)
    // NSQK Mosca Tour at Estadio GNP Seguros CDMX (Jan 23, 2027 21:00 local time)
    property date targetDate: new Date(2027, 0, 23, 21, 0, 0)
    property string venueLabel: "ESTADIO GNP"
    property string tickerText: "ESTADIO GNP SEGUROS · 23 ENE 2027 · ¿ESTAS PONIENDO ATENCION?               "

    readonly property string digitFont: Theme.fontMono
    readonly property string osdFont: Theme.fontMono
    readonly property string posterPath: "file://" + Quickshell.shellPath("assets/nsqk/nsqk-mosca.jpg")
    readonly property string canalBadgePath: "file://" + Quickshell.shellPath("assets/nsqk/canal-600.jpg")

    radius: 13
    gradient: Gradient {
        GradientStop { position: 0.0; color: "#4e5360" }
        GradientStop { position: 0.06; color: "#3d424d" }
        GradientStop { position: 0.50; color: "#2f333d" }
        GradientStop { position: 0.94; color: "#252831" }
        GradientStop { position: 1.0; color: "#191c23" }
    }
    border.color: "#616777"
    border.width: 1
    clip: true

    property int days: 0
    property int hours: 0
    property int minutes: 0
    property int seconds: 0
    property bool eventPassed: false
    property bool eventLive: false
    property bool eventEnded: false

    property bool glitchActive: false
    property real glitchX: 0
    property real glitchY: 0
    property real glitchLabelX: 0
    property real glitchSplit: 1.2
    property real glitchTearY: 0.5
    property real glitchOpacity: 1.0

    readonly property int digitSize: {
        if (root.width >= 580)
            return 46
        if (root.width >= 380)
            return 34
        if (root.width >= 290)
            return 25
        return 20
    }
    readonly property int pillWidth: root.width >= 380 ? 52 : (root.width >= 290 ? 40 : 32)
    readonly property int segSpacing: root.width >= 380 ? 8 : (root.width >= 290 ? 5 : 3)

    function pad2(n: int): string {
        return (n < 10 ? "0" : "") + Math.max(0, n)
    }

    function updateCountdown(): void {
        const target = root.targetDate
        const now = new Date()

        if (target.getTime() <= now.getTime()) {
            const elapsedMs = now.getTime() - target.getTime()
            root.days = 0
            root.hours = 0
            root.minutes = 0
            root.seconds = 0
            root.eventPassed = true
            root.eventLive = elapsedMs < (6 * 3600000)
            root.eventEnded = !root.eventLive
            return
        }

        root.eventPassed = false
        root.eventLive = false
        root.eventEnded = false

        const totalDiffSecs = Math.max(0, Math.floor((target.getTime() - now.getTime()) / 1000))
        root.days = Math.floor(totalDiffSecs / 86400)
        root.hours = Math.floor(totalDiffSecs / 3600) % 24
        root.minutes = Math.floor(totalDiffSecs / 60) % 60
        root.seconds = totalDiffSecs % 60
    }

    component CountdownPill: Item {
        id: pill
        property string value: "00"
        property string label: "DIAS"
        width: root.pillWidth
        height: Math.round(root.digitSize * 1.55)

        Column {
            anchors.centerIn: parent
            spacing: 1

            Item {
                anchors.horizontalCenter: parent.horizontalCenter
                width: digitsMain.implicitWidth
                height: digitsMain.implicitHeight
                transform: Translate {
                    x: root.glitchActive ? root.glitchX : 0
                    y: root.glitchActive ? root.glitchY : 0
                }

                Text {
                    x: root.glitchSplit
                    y: root.glitchActive ? -0.6 : 0
                    text: pill.value
                    font.family: root.digitFont
                    font.pixelSize: root.digitSize
                    font.weight: Font.Bold
                    color: "#ff2d55"
                    opacity: root.glitchActive ? 0.58 : 0.28
                }

                Text {
                    x: -root.glitchSplit
                    y: root.glitchActive ? 0.6 : 0
                    text: pill.value
                    font.family: root.digitFont
                    font.pixelSize: root.digitSize
                    font.weight: Font.Bold
                    color: "#38bdf8"
                    opacity: root.glitchActive ? 0.58 : 0.28
                }

                FallingDigits {
                    id: digitsMain
                    anchors.centerIn: parent
                    value: pill.value
                    fontFamily: root.digitFont
                    pixelSize: root.digitSize
                    fontWeight: Font.Bold
                    textColor: "#f5d033"
                    textStyle: Text.Raised
                    styleColor: Qt.rgba(0, 0, 0, 0.96)
                }
            }

            Item {
                anchors.horizontalCenter: parent.horizontalCenter
                width: labelMain.implicitWidth
                height: labelMain.implicitHeight
                transform: Translate { x: root.glitchActive ? root.glitchLabelX : 0 }

                Text {
                    visible: root.glitchActive
                    x: 1.8
                    text: pill.label
                    font.family: root.osdFont
                    font.pixelSize: 9
                    font.weight: Font.Medium
                    font.letterSpacing: 1.4
                    color: "#ff2d55"
                    opacity: 0.55
                }

                Text {
                    visible: root.glitchActive
                    x: -1.8
                    text: pill.label
                    font.family: root.osdFont
                    font.pixelSize: 9
                    font.weight: Font.Medium
                    font.letterSpacing: 1.4
                    color: "#38bdf8"
                    opacity: 0.55
                }

                Text {
                    id: labelMain
                    text: pill.label
                    font.family: root.osdFont
                    font.pixelSize: 9
                    font.weight: Font.Medium
                    font.letterSpacing: 1.4
                    color: "#cbd5e1"
                }
            }
        }
    }

    Timer {
        interval: 1000
        running: root.visible
        repeat: true
        onTriggered: root.updateCountdown()
    }

    Timer {
        id: glitchResetTimer
        interval: 135
        repeat: false
        onTriggered: {
            root.glitchActive = false
            root.glitchX = 0
            root.glitchY = 0
            root.glitchLabelX = 0
            root.glitchSplit = 1.2
            root.glitchOpacity = 1.0
        }
    }

    Timer {
        interval: root.eventEnded ? 240 : 450
        running: root.visible
        repeat: true
        onTriggered: {
            noiseCanvas.requestPaint()
            if (!root.glitchActive && Math.random() > (root.eventEnded ? 0.80 : 0.89)) {
                root.glitchActive = true
                root.glitchX = (Math.random() > 0.5 ? 1 : -1) * (1.8 + Math.random() * 2.4)
                root.glitchY = (Math.random() - 0.5) * 2.0
                root.glitchLabelX = -root.glitchX * 0.85
                root.glitchSplit = 3.2 + Math.random() * 1.8
                root.glitchTearY = 0.2 + Math.random() * 0.65
                root.glitchOpacity = 0.82
                glitchResetTimer.restart()
            }
        }
    }

    Component.onCompleted: root.updateCountdown()

    Rectangle {
        anchors.fill: parent
        anchors.margins: 1.5
        radius: Math.max(0, root.radius - 1)
        color: "transparent"
        border.color: Qt.rgba(1, 1, 1, 0.09)
        border.width: 1
        z: 1
    }

    Rectangle {
        id: crtBezel
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        anchors.topMargin: 9
        anchors.bottomMargin: 28
        radius: 9
        color: "#0b0d11"
        border.color: "#151820"
        border.width: 1.5
        z: 2

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: 8
            color: "#050608"
            border.color: Qt.rgba(1, 1, 1, 0.06)
            border.width: 1
        }

        Item {
            id: crtScreen
            anchors.fill: parent
            anchors.margins: 4
            layer.enabled: true
            layer.effect: OpacityMask {
                maskSource: Rectangle {
                    width: crtScreen.width
                    height: crtScreen.height
                    radius: 7
                }
            }

            Image {
                width: parent.width
                height: parent.width * (858.0 / 600.0)
                anchors.horizontalCenter: parent.horizontalCenter
                y: -Math.round(height * 0.084)
                source: root.posterPath
                fillMode: Image.PreserveAspectFit
                sourceSize.width: 600
                sourceSize.height: 858
                smooth: true
                asynchronous: true
                opacity: 0.46
            }

            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    orientation: Gradient.Vertical
                    GradientStop { position: 0.0; color: Qt.rgba(0.05, 0.16, 0.48, 0.60) }
                    GradientStop { position: 0.52; color: Qt.rgba(0.07, 0.22, 0.62, 0.54) }
                    GradientStop { position: 1.0; color: Qt.rgba(0.03, 0.10, 0.34, 0.74) }
                }
            }

            Item {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.topMargin: 8
                anchors.leftMargin: 10
                anchors.rightMargin: 12
                height: 38
                z: 4

                Rectangle {
                    anchors.left: parent.left
                    anchors.top: parent.top
                    width: 52
                    height: 38
                    radius: 3
                    color: "#090a0d"
                    border.color: Qt.rgba(0, 0, 0, 0.75)
                    border.width: 1
                    opacity: 0.90
                    clip: true

                    Image {
                        anchors.fill: parent
                        anchors.margins: 1
                        sourceSize: Qt.size(160, 124)
                        source: root.canalBadgePath
                        fillMode: Image.PreserveAspectCrop
                        smooth: true
                    }
                }

                Text {
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.topMargin: 2
                    text: root.eventLive ? "CH 600 · ON AIR" : (root.eventEnded ? "CH 600 · OFF AIR" : ("CH 600 · " + root.venueLabel))
                    color: root.eventLive ? "#ef4444" : Qt.rgba(226 / 255, 232 / 255, 240 / 255, 0.84)
                    font.family: root.osdFont
                    font.pixelSize: 10
                    font.weight: Font.Medium
                    font.letterSpacing: 1.4
                    style: Text.Raised
                    styleColor: Qt.rgba(0, 0, 0, 0.9)
                }
            }

            Item {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 2
                width: root.eventPassed ? statusWrap.implicitWidth : countdownContent.implicitWidth
                height: root.eventPassed ? statusWrap.implicitHeight : countdownContent.implicitHeight
                z: 4

                Item {
                    id: statusWrap
                    visible: root.eventPassed
                    anchors.centerIn: parent
                    implicitWidth: statusMain.implicitWidth
                    implicitHeight: statusMain.implicitHeight
                    opacity: root.glitchOpacity
                    transform: Translate {
                        x: root.glitchActive ? root.glitchX : 0
                        y: root.glitchActive ? root.glitchY : 0
                    }

                    readonly property string statusText: root.eventLive ? "TRANSMISION EN CURSO" : "TRANSMISION FINALIZADA"

                    Text {
                        x: root.glitchSplit
                        y: root.glitchActive ? -0.6 : 0
                        text: statusWrap.statusText
                        font.family: root.osdFont
                        font.pixelSize: root.width >= 380 ? 20 : 16
                        font.weight: Font.Bold
                        font.letterSpacing: 2.0
                        color: "#ff2d55"
                        opacity: root.glitchActive ? 0.58 : 0.28
                    }

                    Text {
                        x: -root.glitchSplit
                        y: root.glitchActive ? 0.6 : 0
                        text: statusWrap.statusText
                        font.family: root.osdFont
                        font.pixelSize: root.width >= 380 ? 20 : 16
                        font.weight: Font.Bold
                        font.letterSpacing: 2.0
                        color: "#38bdf8"
                        opacity: root.glitchActive ? 0.58 : 0.28
                    }

                    Text {
                        id: statusMain
                        text: statusWrap.statusText
                        font.family: root.osdFont
                        font.pixelSize: root.width >= 380 ? 20 : 16
                        font.weight: Font.Bold
                        font.letterSpacing: 2.0
                        color: root.eventLive ? "#f5d033" : "#cbd5e1"
                        style: Text.Raised
                        styleColor: Qt.rgba(0, 0, 0, 0.96)
                    }
                }

                Row {
                    id: countdownContent
                    visible: !root.eventPassed
                    anchors.centerIn: parent
                    opacity: root.glitchOpacity
                    spacing: root.segSpacing

                    CountdownPill { value: root.pad2(root.days); label: "DIAS" }

                    Text {
                        text: ":"
                        font.family: root.digitFont
                        font.pixelSize: Math.round(root.digitSize * 0.78)
                        font.weight: Font.Bold
                        color: "#f5d033"
                        style: Text.Raised
                        styleColor: Qt.rgba(0, 0, 0, 0.96)
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.verticalCenterOffset: -7
                    }

                    CountdownPill { value: root.pad2(root.hours); label: "HRS" }

                    Text {
                        text: ":"
                        font.family: root.digitFont
                        font.pixelSize: Math.round(root.digitSize * 0.78)
                        font.weight: Font.Bold
                        color: "#f5d033"
                        style: Text.Raised
                        styleColor: Qt.rgba(0, 0, 0, 0.96)
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.verticalCenterOffset: -7
                    }

                    CountdownPill { value: root.pad2(root.minutes); label: "MIN" }

                    Text {
                        text: ":"
                        font.family: root.digitFont
                        font.pixelSize: Math.round(root.digitSize * 0.78)
                        font.weight: Font.Bold
                        color: "#f5d033"
                        style: Text.Raised
                        styleColor: Qt.rgba(0, 0, 0, 0.96)
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.verticalCenterOffset: -7
                    }

                    CountdownPill { value: root.pad2(root.seconds); label: "SEG" }
                }

                Rectangle {
                    visible: root.glitchActive
                    x: -16
                    width: parent.width + 32
                    y: Math.round(parent.height * root.glitchTearY)
                    height: 2
                    color: Qt.rgba(191 / 255, 219 / 255, 254 / 255, 0.45)
                }
            }

            Rectangle {
                id: tickerBand
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 6
                height: 20
                color: Qt.rgba(0.02, 0.07, 0.22, 0.46)
                clip: true
                z: 4

                readonly property string phrase: root.tickerText

                Text {
                    id: tickerMeasurer
                    visible: false
                    text: tickerBand.phrase
                    font.family: root.osdFont
                    font.pixelSize: 10
                    font.weight: Font.Medium
                    font.letterSpacing: 1.8
                }

                readonly property real chunkWidth: tickerMeasurer.implicitWidth > 0 ? tickerMeasurer.implicitWidth : 340

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 0

                    NumberAnimation on x {
                        from: -tickerBand.chunkWidth
                        to: 0
                        duration: 9000
                        loops: Animation.Infinite
                        running: root.visible
                    }

                    Repeater {
                        model: 4
                        Text {
                            text: tickerBand.phrase
                            font.family: root.osdFont
                            font.pixelSize: 10
                            font.weight: Font.Medium
                            font.letterSpacing: 1.8
                            color: "#f5d033"
                            style: Text.Raised
                            styleColor: Qt.rgba(0, 0, 0, 0.95)
                        }
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 28
                y: -28
                z: 6
                color: Qt.rgba(0.03, 0.09, 0.28, 0.34)

                Rectangle {
                    anchors.top: parent.top
                    width: parent.width
                    height: 1.5
                    color: Qt.rgba(147 / 255, 197 / 255, 253 / 255, 0.28)
                }
                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 1.5
                    color: Qt.rgba(0, 0, 0, 0.42)
                }

                NumberAnimation on y {
                    from: -28
                    to: crtScreen.height + 28
                    duration: 5200
                    loops: Animation.Infinite
                    running: root.visible
                }
            }

            Canvas {
                anchors.fill: parent
                z: 7
                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    ctx.fillStyle = "rgba(0, 0, 0, 0.28)"
                    for (let y = 0; y < height; y += 3)
                        ctx.fillRect(0, y, width, 1)
                }
            }

            Canvas {
                id: noiseCanvas
                anchors.fill: parent
                z: 8
                onPaint: {
                    const ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    const count = root.eventEnded ? 140 : 55
                    for (let i = 0; i < count; i++) {
                        const rx = Math.random() * width
                        const ry = Math.random() * height
                        const rw = 1 + Math.random() * 2.4
                        const alpha = 0.06 + Math.random() * 0.16
                        ctx.fillStyle = "rgba(219, 234, 254, " + alpha.toFixed(2) + ")"
                        ctx.fillRect(rx, ry, rw, 1)
                    }
                    if (root.eventEnded || Math.random() > 0.38) {
                        const ly = Math.random() * height
                        const lx = Math.random() * (width * 0.30)
                        const lw = width * (0.38 + Math.random() * 0.62)
                        ctx.fillStyle = Math.random() > 0.45
                            ? "rgba(191, 219, 254, 0.22)"
                            : "rgba(0, 0, 0, 0.36)"
                        ctx.fillRect(lx, ly, lw, 1.2)
                    }
                }
            }

            Rectangle {
                anchors.fill: parent
                z: 9
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0.48) }
                    GradientStop { position: 0.08; color: "transparent" }
                    GradientStop { position: 0.92; color: "transparent" }
                    GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.48) }
                }
            }

            Rectangle {
                anchors.fill: parent
                z: 9
                gradient: Gradient {
                    orientation: Gradient.Vertical
                    GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0.40) }
                    GradientStop { position: 0.09; color: Qt.rgba(1, 1, 1, 0.05) }
                    GradientStop { position: 0.35; color: "transparent" }
                    GradientStop { position: 0.90; color: "transparent" }
                    GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.50) }
                }
            }
        }
    }

    Item {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 28
        z: 3

        Rectangle {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: 1
            color: "#14161c"
        }

        Rectangle {
            anchors.top: parent.top
            anchors.topMargin: 1
            anchors.left: parent.left
            anchors.right: parent.right
            height: 1
            color: Qt.rgba(1, 1, 1, 0.08)
        }

        Column {
            anchors.left: parent.left
            anchors.leftMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 1
            spacing: 2.5
            Repeater {
                model: 2
                Row {
                    spacing: 2.5
                    Repeater {
                        model: 5
                        Rectangle { width: 4; height: 2; radius: 0.5; color: "#0b0d12" }
                    }
                }
            }
        }

        Row {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 1
            spacing: 9

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 5
                Repeater {
                    model: 4
                    Rectangle {
                        width: 5
                        height: 5
                        radius: 2.5
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#646b7d" }
                            GradientStop { position: 1.0; color: "#2d313b" }
                        }
                        border.color: "#111318"
                        border.width: 0.8
                    }
                }
            }

            Rectangle {
                width: 30
                height: 12
                radius: 2
                color: "#06070a"
                border.color: "#4d5362"
                border.width: 1
                anchors.verticalCenter: parent.verticalCenter
            }

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 5
                Repeater {
                    model: 4
                    Rectangle {
                        width: 5
                        height: 5
                        radius: 2.5
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#646b7d" }
                            GradientStop { position: 1.0; color: "#2d313b" }
                        }
                        border.color: "#111318"
                        border.width: 0.8
                    }
                }
            }
        }

        Row {
            anchors.right: parent.right
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 1
            spacing: 8

            Item {
                width: 8
                height: 8
                anchors.verticalCenter: parent.verticalCenter

                Rectangle {
                    anchors.centerIn: parent
                    width: 8
                    height: 8
                    radius: 4
                    color: Qt.rgba(239 / 255, 68 / 255, 68 / 255, 0.25)
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: 4
                    height: 4
                    radius: 2
                    color: "#ef4444"

                    SequentialAnimation on opacity {
                        loops: Animation.Infinite
                        running: root.visible
                        NumberAnimation { from: 0.45; to: 1.0; duration: 1400; easing.type: Easing.InOutSine }
                        NumberAnimation { from: 1.0; to: 0.45; duration: 1400; easing.type: Easing.InOutSine }
                    }
                }
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2.5
                Repeater {
                    model: 2
                    Row {
                        spacing: 2.5
                        Repeater {
                            model: 5
                            Rectangle { width: 4; height: 2; radius: 0.5; color: "#0b0d12" }
                        }
                    }
                }
            }
        }
    }
}
